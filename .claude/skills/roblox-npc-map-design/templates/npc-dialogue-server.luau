--!nocheck
--[[
    NPC dialogue — server Script (ServerScriptService).

    Place this next to the NPC controller. It creates a ProximityPrompt on every
    model tagged "Talkable" and serves dialogue from a server-owned table. Works for
    a moving NPC (HumanoidRootPart) and a static vendor (PrimaryPart or any BasePart);
    a static model does not need a Humanoid.

    The client never decides rewards or quest state: it sends a choice index, and
    the server checks the active node for that player, the distance and the index.

    Pair with templates/npc-dialogue-client.luau (LocalScript in StarterPlayerScripts).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PROMPT_RANGE = 9
local CHOICE_RANGE = 14
local TALK_COOLDOWN = 1
local SESSION_TIMEOUT = 60

local remote = ReplicatedStorage:FindFirstChild("NPCDialogue")
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "NPCDialogue"
    remote.Parent = ReplicatedStorage
end

-- Dialogue data is authored on the server. Keys match the model name or the
-- model attribute "DialogueId".
local DIALOGUE = {
    Elder = {
        start = "greet",
        nodes = {
            greet = {
                text = "Traveler. The north bridge is broken, and the road is not safe.",
                choices = {
                    { text = "Who broke it?", next = "who" },
                    { text = "I can fix it.", next = "offer", action = "startQuest" },
                    { text = "Goodbye.", next = nil },
                },
            },
            who = {
                text = "Bandits. They took the bridge stones for their camp.",
                choices = {
                    { text = "I'll get them back.", next = "offer", action = "startQuest" },
                    { text = "Not my problem.", next = nil },
                },
            },
            offer = {
                text = "Bring back three bridge stones and I will pay you well.",
                choices = {
                    { text = "On my way.", next = nil },
                },
            },
        },
    },
}

local talkables = {}
local lastTalk = {}
local sessions = {}

local function send(player, model, nodeId)
    local data = DIALOGUE[model:GetAttribute("DialogueId") or model.Name]
    local node = data and data.nodes[nodeId]
    if not node then
        return false
    end

    local choices = {}
    for index, choice in node.choices or {} do
        table.insert(choices, { text = choice.text, index = index })
    end

    sessions[player] = { model = model, nodeId = nodeId, at = os.clock() }
    remote:FireClient(player, model, nodeId, node.text, choices)
    return true
end

local function close(player)
    sessions[player] = nil
    pcall(function()
        remote:FireClient(player, nil, nil, nil, nil)
    end)
end

-- Server-only side effects. Replace the body with your real quest/profile code.
local function runAction(player, model, action)
    if action == "startQuest" then
        -- local profile = Profiles[player]
        -- if profile.Quests.Bridge ~= "InProgress" then ... end
        -- Never accept this decision from the client.
        player:SetAttribute("QuestBridge", "InProgress")
        return true
    end
    return false
end

local function forgetModel(model)
    talkables[model] = nil
    for player, session in sessions do
        if session.model == model then
            sessions[player] = nil
        end
    end
end

local function setup(model)
    if talkables[model] or not model:IsA("Model") then
        return
    end

    local anchor = model.PrimaryPart
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart")
    if not anchor then
        warn("[NPCDialogue] Talkable has no BasePart to hold the prompt: " .. model:GetFullName())
        return
    end

    talkables[model] = true

    local prompt = model:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then
        prompt = Instance.new("ProximityPrompt")
        prompt.Parent = anchor
    end

    prompt.ActionText = "Talk"
    prompt.ObjectText = model:GetAttribute("DisplayName") or model.Name
    prompt.MaxActivationDistance = PROMPT_RANGE
    prompt.RequiresLineOfSight = true
    prompt.HoldDuration = 0
    prompt.KeyboardKeyCode = Enum.KeyCode.E

    prompt.Triggered:Connect(function(player)
        if not talkables[model] or not model.Parent then
            return
        end

        local now = os.clock()
        if now - (lastTalk[player] or 0) < TALK_COOLDOWN then
            return
        end

        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local characterRoot = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not characterRoot or humanoid.Health <= 0 then
            return
        end
        if (characterRoot.Position - anchor.Position).Magnitude > PROMPT_RANGE + 4 then
            return
        end

        local data = DIALOGUE[model:GetAttribute("DialogueId") or model.Name]
        if not data then
            return
        end

        lastTalk[player] = now
        send(player, model, data.start)
    end)

    model.Destroying:Connect(function()
        forgetModel(model)
    end)
end

-- choiceIndex is the only thing the client sends. The active node and everything
-- else are looked up from the server session created by send().
remote.OnServerEvent:Connect(function(player, model, nodeId, choiceIndex)
    if typeof(model) ~= "Instance" or not talkables[model] then
        return
    end

    local session = sessions[player]
    if not session or session.model ~= model then
        return
    end
    if os.clock() - session.at > SESSION_TIMEOUT then
        sessions[player] = nil
        return
    end
    if typeof(nodeId) ~= "string" or nodeId ~= session.nodeId then
        return
    end
    if typeof(choiceIndex) ~= "number" or choiceIndex % 1 ~= 0 then
        return
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local characterRoot = character and character:FindFirstChild("HumanoidRootPart")
    local npcAnchor = model.PrimaryPart
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart")
    if not humanoid or not characterRoot or not npcAnchor or humanoid.Health <= 0 then
        return
    end
    if (characterRoot.Position - npcAnchor.Position).Magnitude > CHOICE_RANGE then
        return
    end

    local data = DIALOGUE[model:GetAttribute("DialogueId") or model.Name]
    local node = data and data.nodes[nodeId]
    local choice = node and node.choices and node.choices[choiceIndex]
    if not choice then
        return
    end

    if choice.action and not runAction(player, model, choice.action) then
        return
    end

    if choice.next then
        if not send(player, model, choice.next) then
            close(player)
        end
    else
        close(player)
    end
end)

for _, model in CollectionService:GetTagged("Talkable") do
    task.spawn(setup, model)
end
CollectionService:GetInstanceAddedSignal("Talkable"):Connect(function(model)
    task.spawn(setup, model)
end)
CollectionService:GetInstanceRemovedSignal("Talkable"):Connect(function(model)
    talkables[model] = nil
end)

local function watchPlayer(player)
    player.CharacterRemoving:Connect(function()
        if sessions[player] then
            close(player)
        end
    end)
end

for _, player in Players:GetPlayers() do
    watchPlayer(player)
end
Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function(player)
    lastTalk[player] = nil
    sessions[player] = nil
end)
