// Pushes src/ into the place open in Roblox Studio through Studio's built-in MCP server,
// using the same mapping as default.project.json (Rojo conventions):
//   src/shared -> ReplicatedStorage.Shared (Folder of ModuleScripts)
//   src/server -> ServerScriptService.Server (init.server.luau = Script, others = ModuleScripts)
//   src/client -> StarterPlayer.StarterPlayerScripts.Client (init.client.luau = LocalScript)
//
//   node projects/nasgor-km13/tools/sync-studio.mjs [--lobby] [--level] [--models] [--setup]
//     --lobby   push lobby/src into the lobby place (94201898220606) instead of the game
//     --level   rebuild Workspace.KM13 (or Workspace.Lobby) in edit mode after syncing
//     --models  rewrite ServerStorage.KM13Models (the stored NPC models) from the builders
//     --setup   apply place settings (streaming off, first-person camera, no auto-spawn;
//               for the lobby: streaming off, default Baseplate and SpawnLocation removed)
// STUDIO_ID selects a Studio instance when several are open.
import { spawn, spawnSync } from 'node:child_process'
import { readFileSync, readdirSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')
const args = new Set(process.argv.slice(2))
const lobby = args.has('--lobby')
const srcRoot = lobby ? join(root, 'lobby', 'src') : join(root, 'src')
const placeId = lobby ? '94201898220606' : '125743505115813'
if (lobby && args.has('--models')) { console.error('--models is for the game place only'); process.exit(1) }

// Keep the generated modules in step with their JSON sources.
if (!lobby) {
  spawnSync(process.execPath, [join(root, 'tools', 'gen-ghostparts.mjs')], { stdio: 'inherit' })
  spawnSync(process.execPath, [join(root, 'tools', 'gen-lang.mjs')], { stdio: 'inherit' })
}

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
	-- keep the children while the container changes class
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
sp.CharacterWalkSpeed = 10
sp.CharacterUseJumpPower = true
sp.CharacterJumpPower = 0
sp.EnableMouseLockOption = false
game:GetService("Players").CharacterAutoLoads = false
for _, name in { "Baseplate", "SpawnLocation" } do
	local old = workspace:FindFirstChild(name)
	if old then old:Destroy() end
end
return "place settings applied"
`

const LOBBY_SETUP = `
-- small map, and every tent sign must exist on the client
workspace.StreamingEnabled = false
for _, name in { "Baseplate", "SpawnLocation" } do
	local old = workspace:FindFirstChild(name)
	if old then old:Destroy() end
end
return "lobby settings applied"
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
	local level = require(game.ServerScriptService.Server.Level:Clone())
	local km = level.build(true)
	return km.Name .. " built, version " .. tostring(km:GetAttribute("Version")) .. ", " .. #km:GetDescendants() .. " instances"
end)
fresh:Destroy()
real.Name = "Shared"
if not ok then error(result) end
return result
`

// Same fresh-clone trick for the NPC builders.
const MODELS = `
local RS = game:GetService("ReplicatedStorage")
local real = RS:FindFirstChild("Shared")
real.Name = "Shared__real"
local fresh = real:Clone()
fresh.Name = "Shared"
fresh.Parent = RS
local ok, result = pcall(function()
	local Npc = require(game.ServerScriptService.Server.Npc:Clone())
	return "models: " .. Npc.exportModels()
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
// Exporting the models builds about 40 avatar rigs, which takes a while.
const timer = setTimeout(() => { console.error('timed out'); proc.kill(); process.exit(2) }, args.has('--models') ? 480000 : 180000)

await request('initialize', { protocolVersion: '2025-06-18', capabilities: {}, clientInfo: { name: 'nasgor-sync', version: '1' } })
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
if (args.has('--setup')) ok = (await run(lobby ? LOBBY_SETUP : SETUP)) && ok
if (args.has('--level')) ok = (await run(LEVEL)) && ok
if (args.has('--models')) ok = (await run(MODELS)) && ok
clearTimeout(timer)
proc.kill()
process.exit(ok ? 0 : 1)
