"""Small Blender helpers for review renders (exec'd through the Blender MCP)."""
import bpy, mathutils, math, os

REVIEW = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\workspace\2026-11-14_karakter-3d-uji-charakuru\review"


def setup_render(res=900, engine='BLENDER_EEVEE_NEXT'):
    sc = bpy.context.scene
    try:
        sc.render.engine = engine
    except Exception:
        sc.render.engine = 'BLENDER_EEVEE'
    sc.render.resolution_x = res
    sc.render.resolution_y = res
    sc.render.film_transparent = False
    sc.view_settings.view_transform = 'Standard'
    if sc.world is None:
        sc.world = bpy.data.worlds.new('World')
    sc.world.use_nodes = True
    bg = sc.world.node_tree.nodes.get('Background')
    bg.inputs[0].default_value = (0.55, 0.55, 0.58, 1)
    bg.inputs[1].default_value = 1.0
    if 'KeyLight' not in bpy.data.objects:
        l = bpy.data.lights.new('KeyLight', 'SUN'); l.energy = 2.5
        o = bpy.data.objects.new('KeyLight', l); sc.collection.objects.link(o)
        o.rotation_euler = (math.radians(50), 0, math.radians(20))


def cam(name='ReviewCam'):
    sc = bpy.context.scene
    c = bpy.data.objects.get(name)
    if c is None:
        cd = bpy.data.cameras.new(name); c = bpy.data.objects.new(name, cd); sc.collection.objects.link(c)
    sc.camera = c
    return c


def shot(path, center, direction, ortho_scale, dist=10.0, hide=()):
    """direction: unit vector from target to camera, e.g. (0,-1,0) = front (model faces -Y)."""
    c = cam(); c.data.type = 'ORTHO'; c.data.ortho_scale = ortho_scale
    c.data.clip_end = 100
    center = mathutils.Vector(center); d = mathutils.Vector(direction).normalized()
    c.location = center + d * dist
    c.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    hidden = []
    for n in hide:
        o = bpy.data.objects.get(n)
        if o and not o.hide_render:
            o.hide_render = True; hidden.append(o)
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    for o in hidden:
        o.hide_render = False
    return path


VIEWS = {'front': (0, -1, 0), 'back': (0, 1, 0), 'left': (1, 0, 0), 'right': (-1, 0, 0),
         'q34': (0.7, -0.7, 0.15)}
