#!/usr/bin/env node
// Blender MCP bridge for OpenCode (and every other MCP client).
//
// Blender's official "MCP" extension (lab_blender_org/mcp, Blender 5.1+) opens a
// TCP socket on localhost:9876 and executes Python in the running app. It speaks
// null-byte-delimited JSON: send {"type":"execute","code":"...","strict_json":true}
// followed by "\0", and read back one JSON object up to "\0". Whatever the code
// assigns to `result` (a dict) comes back.
//
// This file turns that socket into a normal MCP stdio server, with the tool names
// the Blender skills in .agents/skills/ use: execute_blender_code,
// get_objects_summary, get_object_detail_summary, get_screenshot_of_area_as_image,
// render_viewport_to_path, jump_to_view3d_object_by_name.
//
// It never starts Blender: if nothing answers, the tool says so and the agent
// stops. BLENDER_MCP_HOST / BLENDER_MCP_PORT override the address.

import net from 'node:net';
import os from 'node:os';
import path from 'node:path';
import { existsSync, readdirSync, readFileSync, rmSync, statSync } from 'node:fs';

const HOST = process.env.BLENDER_MCP_HOST || '127.0.0.1';
const PORT = Number(process.env.BLENDER_MCP_PORT || 9876);
const MCP_NAME = 'blender';
const CONNECT_TIMEOUT = 4000;
const STAMP = `${process.pid}`;

const send = message => process.stdout.write(`${JSON.stringify(message)}\n`);

// ---------------------------------------------------------------------------
// Blender socket.

class BlenderError extends Error {}

const NOT_RUNNING = `Nothing answered on ${HOST}:${PORT}. Open Blender and turn on the MCP add-on (Preferences > Add-ons > MCP), then try again.`;

function blenderCall(payload, timeoutMs = 300000) {
  return new Promise((resolve, reject) => {
    const socket = net.createConnection({ host: HOST, port: PORT });
    let buffer = '';
    let settled = false;

    const finish = (error, value) => {
      if (settled) return;
      settled = true;
      clearTimeout(connectTimer);
      clearTimeout(callTimer);
      socket.destroy();
      if (error) reject(error);
      else resolve(value);
    };

    const connectTimer = setTimeout(() => finish(new BlenderError(NOT_RUNNING)), CONNECT_TIMEOUT);
    const callTimer = setTimeout(
      () => finish(new BlenderError(`Blender did not answer within ${Math.round(timeoutMs / 1000)} s. It may be busy or showing a modal dialog.`)),
      timeoutMs,
    );

    socket.setNoDelay(true);
    socket.on('connect', () => {
      clearTimeout(connectTimer);
      socket.write(`${JSON.stringify(payload)}\0`);
    });
    socket.on('data', chunk => {
      buffer += chunk.toString('utf8');
      const end = buffer.indexOf('\0');
      if (end < 0) return;
      try {
        finish(null, JSON.parse(buffer.slice(0, end)));
      } catch (error) {
        finish(new BlenderError(`Unreadable answer from Blender: ${error.message}`));
      }
    });
    socket.on('error', error => finish(new BlenderError(error.code === 'ECONNREFUSED' ? NOT_RUNNING : error.message)));
    socket.on('close', () => {
      if (!settled && buffer.length === 0) finish(new BlenderError('Blender closed the connection without answering.'));
    });
  });
}

// The add-on runs every request in a fresh namespace, so each snippet imports
// what it uses and reports through `result`.
async function execute(code, { timeoutMs } = {}) {
  const response = await blenderCall({ type: 'execute', code, strict_json: true }, timeoutMs);
  if (response.status !== 'ok') {
    const extra = [response.stdout, response.stderr].filter(Boolean).join('\n');
    throw new BlenderError(extra ? `${response.message}\n${extra}` : String(response.message || 'Blender returned an error.'));
  }
  return { result: response.result, stdout: response.stdout, stderr: response.stderr };
}

// JS value -> Python literal, so Windows paths and quotes survive the trip.
function pyLit(value) {
  if (value === null || value === undefined) return 'None';
  if (typeof value === 'number') return Number.isFinite(value) ? String(value) : 'None';
  if (typeof value === 'boolean') return value ? 'True' : 'False';
  if (typeof value === 'string') return `'${value.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\r/g, '\\r').replace(/\n/g, '\\n')}'`;
  if (Array.isArray(value)) return `[${value.map(pyLit).join(', ')}]`;
  const entries = Object.entries(value).map(([key, item]) => `${pyLit(key)}: ${pyLit(item)}`);
  return `{${entries.join(', ')}}`;
}

const script = (args, body) => `import bpy, os, sys\n_args = ${pyLit(args)}\n${body}`;

const tempPath = suffix => path.join(os.tmpdir(), `blender-mcp-${STAMP}${suffix}`);

// ---------------------------------------------------------------------------
// Python snippets.

const AREA_SCREENSHOT = `
import base64
area_ui_type = _args.get("area") or "VIEW_3D"
max_size = int(_args.get("max_size") or 1600)
raw_path = _args["raw_path"]
small_path = _args["small_path"]
shot = None
for win in bpy.context.window_manager.windows:
    for area in win.screen.areas:
        if area.type != area_ui_type:
            continue
        region = next((r for r in area.regions if r.type == "WINDOW"), None)
        try:
            with bpy.context.temp_override(window=win, screen=win.screen, area=area, region=region):
                bpy.ops.screen.screenshot_area(filepath=raw_path)
            shot = raw_path
        except Exception as ex:
            shot = None
            shot_error = str(ex)
        break
    if shot:
        break
if not shot or not os.path.exists(raw_path):
    result = {"error": "Could not screenshot a " + area_ui_type + " area. " + str(_args.get("area")) + " " + str(locals().get("shot_error", ""))}
else:
    used = raw_path
    width = height = 0
    img = bpy.data.images.load(raw_path, check_existing=False)
    width, height = img.size
    longest = max(width, height)
    if longest > max_size:
        scale = max_size / float(longest)
        img.scale(max(1, int(round(width * scale))), max(1, int(round(height * scale))))
        img.filepath_raw = small_path
        img.file_format = "PNG"
        img.save()
        used = small_path
        width, height = img.size
    bpy.data.images.remove(img)
    with open(used, "rb") as handle:
        payload = base64.b64encode(handle.read()).decode("ascii")
    result = {"path": used, "width": int(width), "height": int(height), "base64": payload}
`;

const OBJECTS_SUMMARY = `
scene = bpy.context.scene
objects = []
for ob in scene.objects:
    item = {"name": ob.name, "type": ob.type}
    if ob.type == "MESH":
        item["verts"] = len(ob.data.vertices)
        item["faces"] = len(ob.data.polygons)
    item["parent"] = ob.parent.name if ob.parent else None
    item["modifiers"] = [m.name + ":" + m.type for m in ob.modifiers]
    item["hidden"] = ob.hide_viewport
    item["location"] = [round(v, 4) for v in ob.matrix_world.translation]
    objects.append(item)
result = {"scene": scene.name, "frame": scene.frame_current, "count": len(objects), "objects": objects}
`;

const OBJECT_DETAIL = `
ob = bpy.data.objects.get(_args["name"])
if ob is None:
    result = {"error": "No object named " + repr(_args["name"])}
else:
    data = {"name": ob.name, "type": ob.type,
            "parent": ob.parent.name if ob.parent else None,
            "matrix_world": [[round(v, 5) for v in row] for row in ob.matrix_world],
            "dimensions": [round(v, 4) for v in ob.dimensions],
            "location": [round(v, 4) for v in ob.matrix_world.translation],
            "hide_viewport": ob.hide_viewport, "hide_render": ob.hide_render,
            "modifiers": [{"name": m.name, "type": m.type, "show_viewport": m.show_viewport} for m in ob.modifiers],
            "materials": [slot.material.name if slot.material else None for slot in ob.material_slots],
            "vertex_groups": [g.name for g in ob.vertex_groups],
            "constraints": [c.type for c in ob.constraints]}
    if ob.type == "MESH":
        data["verts"] = len(ob.data.vertices)
        data["edges"] = len(ob.data.edges)
        data["faces"] = len(ob.data.polygons)
        data["uv_layers"] = [uv.name for uv in ob.data.uv_layers]
        data["colour_attributes"] = [a.name for a in ob.data.color_attributes]
        data["shape_keys"] = [k.name for k in ob.data.shape_keys.key_blocks] if ob.data.shape_keys else []
        images = set()
        for slot in ob.material_slots:
            material = slot.material
            if not material or not material.use_nodes:
                continue
            for node in material.node_tree.nodes:
                if node.type == "TEX_IMAGE" and node.image:
                    images.add(node.image.name)
        data["textures"] = sorted(images)
    if ob.type == "ARMATURE":
        data["bones"] = [b.name for b in ob.data.bones]
    result = data
`;

const VIEWPORT_RENDER = `
scene = bpy.context.scene
target = _args["path"]
scene.render.filepath = target
scene.render.image_settings.file_format = "PNG"
scene.render.resolution_percentage = 100
if _args.get("width"):
    scene.render.resolution_x = int(_args["width"])
if _args.get("height"):
    scene.render.resolution_y = int(_args["height"])
done = False
failure = None
for win in bpy.context.window_manager.windows:
    for area in win.screen.areas:
        if area.type != "VIEW_3D":
            continue
        region = next((r for r in area.regions if r.type == "WINDOW"), None)
        try:
            with bpy.context.temp_override(window=win, screen=win.screen, area=area, region=region):
                bpy.ops.render.opengl(write_still=True, view_context=True)
            done = True
        except Exception as ex:
            failure = str(ex)
        break
    if done:
        break
written = None
folder = os.path.dirname(target)
stem = os.path.splitext(os.path.basename(target))[0]
if os.path.isdir(folder):
    candidates = [os.path.join(folder, name) for name in os.listdir(folder) if name.startswith(stem)]
    if candidates:
        written = max(candidates, key=os.path.getmtime)
        if written != target and os.path.exists(target):
            written = target
result = {"rendered": done, "requested": target, "written": written, "exists": bool(written and os.path.exists(written)), "error": failure}
`;

const FRAME_OBJECT = `
ob = bpy.data.objects.get(_args["name"])
if ob is None:
    result = {"error": "No object named " + repr(_args["name"])}
else:
    distance = max(max(ob.dimensions), 0.1) * 2.2
    framed = 0
    for win in bpy.context.window_manager.windows:
        for area in win.screen.areas:
            if area.type != "VIEW_3D":
                continue
            for space in area.spaces:
                if space.type != "VIEW_3D":
                    continue
                space.region_3d.view_location = ob.matrix_world.translation
                space.region_3d.view_distance = distance
                space.region_3d.view_perspective = "PERSP"
                framed += 1
    result = {"framed": framed, "location": [round(v, 4) for v in ob.matrix_world.translation], "distance": round(distance, 4)}
`;

// ---------------------------------------------------------------------------
// Tools.

const text = description => ({ type: 'string', description });

const TOOLS = [
  {
    name: 'execute_blender_code',
    description:
      'Run Python inside the Blender window the user already has open. Assign a JSON-serialisable dict to `result`; printed output is not returned. Each call starts in a fresh namespace, so re-import what you need (modules stay cached). Use it for every change and every measurement: work in small steps, then take a viewport screenshot and look at it.',
    properties: { code: text('Python source. Set `result = {"key": value}` to return data.') },
    required: ['code'],
    run: async args => {
      if (!args.code) throw new BlenderError('`code` is required.');
      const { result, stdout, stderr } = await execute(String(args.code));
      const parts = [JSON.stringify(result, null, 2)];
      if (stdout) parts.push(`stdout:\n${stdout}`);
      if (stderr) parts.push(`stderr:\n${stderr}`);
      return { text: parts.join('\n\n') };
    },
  },
  {
    name: 'get_objects_summary',
    description:
      'List every object in the open scene: type, vertex and face counts, parent, modifiers, hidden flag and world location. Call it before touching anything, so you know the real names.',
    properties: {},
    run: async () => {
      const { result } = await execute(script({}, OBJECTS_SUMMARY));
      return { text: JSON.stringify(result, null, 2) };
    },
  },
  {
    name: 'get_object_detail_summary',
    description:
      'Full detail of one object: transform, dimensions, modifiers, materials, vertex groups, UV layers, colour attributes, shape keys, textures used, and the bone list for an armature.',
    properties: { name: text('Object name exactly as listed by get_objects_summary.') },
    required: ['name'],
    run: async args => {
      if (!args.name) throw new BlenderError('`name` is required.');
      const { result } = await execute(script({ name: String(args.name) }, OBJECT_DETAIL));
      if (result?.error) throw new BlenderError(result.error);
      return { text: JSON.stringify(result, null, 2) };
    },
  },
  {
    name: 'get_screenshot_of_area_as_image',
    description:
      'Screenshot an area of the running Blender UI and return it as a picture. area_ui_type="VIEW_3D" for the viewport, "IMAGE_EDITOR" for a texture, "NODE_EDITOR" for shader nodes. Set the view, framing and shading with execute_blender_code first.',
    properties: {
      area_ui_type: text('Blender area type, for example VIEW_3D. Default VIEW_3D.'),
      max_size: { type: 'integer', description: 'Longest side in pixels; bigger screenshots are scaled down. Default 1600.' },
    },
    run: async args => {
      const rawPath = tempPath('-area.png');
      const smallPath = tempPath('-area-small.png');
      const { result } = await execute(
        script({ area: args.area_ui_type || 'VIEW_3D', max_size: args.max_size || 1600, raw_path: rawPath, small_path: smallPath }, AREA_SCREENSHOT),
        { timeoutMs: 180000 },
      );
      if (!result?.base64) throw new BlenderError(result?.error || 'Blender did not return a screenshot.');
      return {
        text: `Viewport screenshot ${result.width}x${result.height}: ${result.path}`,
        image: { data: result.base64, mime: 'image/png' },
      };
    },
  },
  {
    name: 'render_viewport_to_path',
    description:
      'Render the viewport (OpenGL, current shading) to a PNG on disk, for review and contact sheets. Set the camera, frame and resolution with execute_blender_code first.',
    properties: {
      path: text('Absolute path of the PNG to write.'),
      width: { type: 'integer', description: 'Resolution X in pixels. Defaults to the scene setting.' },
      height: { type: 'integer', description: 'Resolution Y in pixels. Defaults to the scene setting.' },
    },
    required: ['path'],
    run: async args => {
      if (!args.path) throw new BlenderError('`path` is required.');
      const { result } = await execute(
        script({ path: String(args.path), width: args.width, height: args.height }, VIEWPORT_RENDER),
        { timeoutMs: 180000 },
      );
      if (!result?.rendered) throw new BlenderError(result?.error || 'The viewport render failed.');
      return { text: `Rendered ${result.written || result.requested}` };
    },
  },
  {
    name: 'jump_to_view3d_object_by_name',
    description:
      'Frame an object in every 3D viewport without changing the selection. Use it before a screenshot so the picture shows that object.',
    properties: { name: text('Object name exactly as listed by get_objects_summary.') },
    required: ['name'],
    run: async args => {
      if (!args.name) throw new BlenderError('`name` is required.');
      const { result } = await execute(script({ name: String(args.name) }, FRAME_OBJECT));
      if (result?.error) throw new BlenderError(result.error);
      return { text: JSON.stringify(result, null, 2) };
    },
  },
];

const listedTools = TOOLS.map(tool => ({
  name: tool.name,
  description: tool.description,
  inputSchema: {
    type: 'object',
    properties: tool.properties,
    ...(tool.required ? { required: tool.required } : {}),
  },
}));

for (const leftover of [tempPath('-area.png'), tempPath('-area-small.png')]) {
  if (existsSync(leftover)) {
    try { rmSync(leftover, { force: true }); } catch {}
  }
}

// ---------------------------------------------------------------------------
// MCP stdio.

const INSTRUCTIONS = [
  'Blender runs in the app the user already has open: never start `blender -b`, never open a second copy.',
  'Assign a JSON-serialisable dict to `result` in execute_blender_code.',
  'After every change take a get_screenshot_of_area_as_image of the VIEW_3D area and look at the picture before the next step.',
  `If ${HOST}:${PORT} does not answer, reply with one line starting BLOCKED: and stop.`,
].join(' ');

async function handle({ id, method, params }) {
  if (method === 'initialize') {
    return send({
      jsonrpc: '2.0',
      id,
      result: {
        protocolVersion: params?.protocolVersion || '2025-06-18',
        capabilities: { tools: {} },
        serverInfo: { name: MCP_NAME, version: '1.0.0' },
        instructions: INSTRUCTIONS,
      },
    });
  }
  if (id === undefined) return undefined;
  if (method === 'ping') return send({ jsonrpc: '2.0', id, result: {} });
  if (method === 'tools/list') return send({ jsonrpc: '2.0', id, result: { tools: listedTools } });
  if (method === 'tools/call') {
    const tool = TOOLS.find(item => item.name === params?.name);
    if (!tool) return send({ jsonrpc: '2.0', id, error: { code: -32602, message: `Unknown tool ${params?.name}` } });
    try {
      const { text: body, image } = await tool.run(params.arguments || {});
      const content = [{ type: 'text', text: body }];
      if (image) content.push({ type: 'image', data: image.data, mimeType: image.mime });
      return send({ jsonrpc: '2.0', id, result: { content } });
    } catch (error) {
      return send({ jsonrpc: '2.0', id, result: { content: [{ type: 'text', text: String(error.message || error) }], isError: true } });
    }
  }
  return send({ jsonrpc: '2.0', id, error: { code: -32601, message: `Unknown method ${method}` } });
}

let pending = '';
process.stdin.on('data', chunk => {
  pending += chunk.toString('utf8');
  let index;
  while ((index = pending.indexOf('\n')) >= 0) {
    const line = pending.slice(0, index);
    pending = pending.slice(index + 1);
    if (!line.trim()) continue;
    let message;
    try { message = JSON.parse(line); } catch { continue; }
    handle(message).catch(error => {
      if (message.id !== undefined) send({ jsonrpc: '2.0', id: message.id, error: { code: -32603, message: String(error.message || error) } });
    });
  }
});
process.stdin.on('end', () => process.exit(0));
