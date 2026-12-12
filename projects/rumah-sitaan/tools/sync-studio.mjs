// Pushes src/ into the place open in Roblox Studio through Studio's built-in MCP server,
// using the same mapping as default.project.json (Rojo conventions):
//   src/shared -> ReplicatedStorage.Shared (Folder of ModuleScripts)
//   src/server -> ServerScriptService.Server (init.server.luau = Script, others = ModuleScripts)
//   src/client -> StarterPlayer.StarterPlayerScripts.Client (init.client.luau = LocalScript)
//
//   node projects/rumah-sitaan/tools/sync-studio.mjs [--setup] [--level]
//     --setup   apply place settings (streaming off, first-person camera, lighting, removes
//               the default Baseplate and SpawnLocation)
//     --level   rebuild Workspace.RumahSitaan (houses, warehouse, lobby yard) in Edit mode
// STUDIO_ID selects a Studio instance when several are open.
import { spawn } from 'node:child_process'
import { readFileSync, readdirSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')
const args = new Set(process.argv.slice(2))
const srcRoot = join(root, 'src')
const placeId = '103475162405573'

function container(dir, parentPath, name, folderClass, initSuffix, initClass) {
  const files = readdirSync(join(srcRoot, dir)).filter(f => f.endsWith('.luau')).sort()
  const node = { parentPath, name, className: folderClass, source: null, children: [] }
  for (const file of files) {
    const source = readFileSync(join(srcRoot, dir, file), 'utf8')
    if (initSuffix && file === `init.${initSuffix}.luau`) {
      node.className = initClass
      node.source = source
    } else {
      node.children.push({ name: file.replace(/\.luau$/, ''), className: 'ModuleScript', source })
    }
  }
  return node
}

const containers = [
  container('shared', ['ReplicatedStorage'], 'Shared', 'Folder'),
  container('server', ['ServerScriptService'], 'Server', 'Folder', 'server', 'Script'),
  container('client', ['StarterPlayer', 'StarterPlayerScripts'], 'Client', 'Folder', 'client', 'LocalScript'),
]

function longString(text) {
  let level = 1
  while (text.includes(']' + '='.repeat(level) + ']')) level++
  const eq = '='.repeat(level)
  return `[${eq}[${text}]${eq}]`
}

const SYNC = `
local HttpService = game:GetService("HttpService")
local data = HttpService:JSONDecode(%PAYLOAD%)
local parent: Instance = game
for _, n in data.parentPath do
	parent = parent:FindFirstChild(n) or game:GetService(n)
end
local node = parent:FindFirstChild(data.name)
if node and node.ClassName ~= data.className then
	local replacement = Instance.new(data.className)
	replacement.Name = data.name
	for _, c in node:GetChildren() do
		c.Parent = replacement
	end
	node:Destroy()
	replacement.Parent = parent
	node = replacement
end
if not node then
	node = Instance.new(data.className)
	node.Name = data.name
	node.Parent = parent
end
local changed = 0
if data.source and (node :: any).Source ~= data.source then
	(node :: any).Source = data.source
	changed += 1
end
local keep = {}
for _, c in data.children do
	keep[c.name] = true
	local inst = node:FindFirstChild(c.name)
	if inst and inst.ClassName ~= c.className then
		inst:Destroy()
		inst = nil
	end
	if not inst then
		inst = Instance.new(c.className)
		inst.Name = c.name
		inst.Parent = node
	end
	if (inst :: any).Source ~= c.source then
		(inst :: any).Source = c.source
		changed += 1
	end
end
local removed = 0
for _, c in node:GetChildren() do
	if not keep[c.Name] and c:IsA("LuaSourceContainer") then
		c:Destroy()
		removed += 1
	end
end
return data.name .. ": " .. #data.children .. " modules, " .. changed .. " updated, " .. removed .. " removed"
`

const SETUP = `
workspace.StreamingEnabled = false
local sp = game:GetService("StarterPlayer")
sp.CameraMode = Enum.CameraMode.LockFirstPerson
sp.CharacterWalkSpeed = 12
sp.CharacterUseJumpPower = true
sp.CharacterJumpPower = 0
sp.EnableMouseLockOption = false
for _, name in { "Baseplate", "SpawnLocation" } do
	local old = workspace:FindFirstChild(name)
	if old then old:Destroy() end
end
local lighting = game:GetService("Lighting")
local ok = pcall(function()
	(lighting :: any).Technology = Enum.Technology.Future
end)
return "place settings applied" .. (if ok then ", lighting Future" else ", set Lighting.Technology = Future by hand")
`

// Requires cache per ModuleScript, so build with fresh clones of Shared and Level.
const LEVEL = `
local RS = game:GetService("ReplicatedStorage")
local real = RS:FindFirstChild("Shared")
real.Name = "Shared__real"
local fresh = real:Clone()
fresh.Name = "Shared"
fresh.Parent = RS
local ok, result = pcall(function()
	local server = game.ServerScriptService.Server:Clone()
	local level = require(server.Level)
	local built = level.build(true)
	local n = #built:GetDescendants()
	server:Destroy()
	return built.Name .. " built, version " .. tostring(built:GetAttribute("Version")) .. ", " .. n .. " instances"
end)
fresh:Destroy()
real.Name = "Shared"
if not ok then error(result) end
return result
`

// --- minimal MCP stdio client -------------------------------------------------------
const bat = join(process.env.LOCALAPPDATA || '', 'Roblox', 'mcp.bat')
const proc = spawn('cmd.exe', ['/c', bat], { stdio: ['pipe', 'pipe', 'pipe'] })
let buffer = ''
const pending = new Map()
proc.stdout.on('data', chunk => {
  buffer += chunk
  let i
  while ((i = buffer.indexOf('\n')) >= 0) {
    const line = buffer.slice(0, i)
    buffer = buffer.slice(i + 1)
    let msg
    try { msg = JSON.parse(line) } catch { continue }
    if (msg.id != null && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id) }
  }
})
let nextId = 1
const request = (method, params) => new Promise(resolve => {
  const id = nextId++
  pending.set(id, resolve)
  proc.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n')
})
const text = r => (r.result?.content || []).map(c => c.text || '').join('\n') + (r.error ? 'ERROR ' + JSON.stringify(r.error) : '')
const fail = r => r.error || r.result?.isError
const timer = setTimeout(() => { console.error('timed out'); proc.kill(); process.exit(2) }, 300000)

await request('initialize', { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'rumah-sitaan-sync', version: '1' } })
proc.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n')

let studio = process.env.STUDIO_ID
if (!studio) {
  const list = JSON.parse(text(await request('tools/call', { name: 'list_roblox_studios', arguments: {} })))
  const studios = list.studios || []
  const match = studios.find(s => s.name.includes(placeId)) || (studios.length === 1 ? studios[0] : null)
  if (!match) { console.error('Pick a Studio with STUDIO_ID:', studios); process.exit(1) }
  studio = match.id
  console.log('studio:', match.name)
}
const run = async (code, label) => {
  const r = await request('tools/call', { name: 'execute_luau', arguments: { studio_id: studio, datamodel_type: 'Edit', code } })
  console.log((fail(r) ? 'FAILED ' : '') + (label ? label + ': ' : '') + text(r))
  return !fail(r)
}

let ok = true
for (const c of containers) ok = (await run(SYNC.replace('%PAYLOAD%', longString(JSON.stringify(c))))) && ok
if (args.has('--setup')) ok = (await run(SETUP)) && ok
if (args.has('--level')) ok = (await run(LEVEL)) && ok
clearTimeout(timer)
proc.kill()
process.exit(ok ? 0 : 1)
