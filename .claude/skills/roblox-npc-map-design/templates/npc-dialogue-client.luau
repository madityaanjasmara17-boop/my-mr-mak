--!nocheck
--[[
    NPC dialogue — client LocalScript (StarterPlayerScripts).

    Renders the panel for templates/npc-dialogue-server.luau. It only draws text and
    sends the chosen index back; it never grants a reward or changes quest state.

    Server contract:
        remote:FireClient(player, model, nodeId, text, choices)
        choices = { { text = string, index = number }, ... }
        remote:FireClient(player, nil, nil, nil, nil)   -- close

    Client reply:
        remote:FireServer(model, nodeId, choiceIndex)
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remote = ReplicatedStorage:WaitForChild("NPCDialogue", 30)
if not remote then
    warn("[NPCDialogue] RemoteEvent 'NPCDialogue' was not found.")
    return
end

local COLORS = {
    panelTop = Color3.fromRGB(31, 34, 41),
    panelBottom = Color3.fromRGB(18, 19, 23),
    border = Color3.fromRGB(255, 196, 92),
    text = Color3.fromRGB(242, 240, 233),
    muted = Color3.fromRGB(158, 160, 168),
    button = Color3.fromRGB(39, 42, 50),
    buttonHover = Color3.fromRGB(54, 58, 68),
    accent = Color3.fromRGB(255, 196, 92),
}

local TYPE_SPEED = 0.014
local CHOICE_LOCK = 1.5

-- UI -------------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "NPCDialogueGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 20
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -24)
panel.Size = UDim2.new(0.92, 0, 0, 300)
panel.BackgroundColor3 = COLORS.panelTop
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(280, 260)
sizeConstraint.MaxSize = Vector2.new(640, 320)
sizeConstraint.Parent = panel

local panelGradient = Instance.new("UIGradient")
panelGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, COLORS.panelTop),
    ColorSequenceKeypoint.new(1, COLORS.panelBottom),
})
panelGradient.Rotation = 90
panelGradient.Parent = panel

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 14)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = COLORS.border
panelStroke.Thickness = 1
panelStroke.Transparency = 0.55
panelStroke.Parent = panel

local accentLine = Instance.new("Frame")
accentLine.Name = "AccentLine"
accentLine.Size = UDim2.new(1, 0, 0, 2)
accentLine.BackgroundColor3 = COLORS.accent
accentLine.BorderSizePixel = 0
accentLine.ZIndex = 2
accentLine.Parent = panel

local accentCorner = Instance.new("UICorner")
accentCorner.CornerRadius = UDim.new(1, 0)
accentCorner.Parent = accentLine

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 16)
padding.PaddingBottom = UDim.new(0, 14)
padding.PaddingLeft = UDim.new(0, 18)
padding.PaddingRight = UDim.new(0, 18)
padding.Parent = panel

local speaker = Instance.new("TextLabel")
speaker.Name = "Speaker"
speaker.BackgroundTransparency = 1
speaker.Size = UDim2.new(1, -36, 0, 22)
speaker.Font = Enum.Font.GothamBold
speaker.TextSize = 15
speaker.TextColor3 = COLORS.accent
speaker.TextXAlignment = Enum.TextXAlignment.Left
speaker.TextYAlignment = Enum.TextYAlignment.Center
speaker.Text = ""
speaker.Parent = panel

local closeButton = Instance.new("TextButton")
closeButton.Name = "Close"
closeButton.AnchorPoint = Vector2.new(1, 0)
closeButton.Position = UDim2.new(1, 0, 0, -2)
closeButton.Size = UDim2.fromOffset(30, 30)
closeButton.BackgroundTransparency = 1
closeButton.Text = "×"
closeButton.TextSize = 22
closeButton.Font = Enum.Font.Gotham
closeButton.TextColor3 = COLORS.muted
closeButton.AutoButtonColor = false
closeButton.Selectable = true
closeButton.SelectionOrder = 0
closeButton.Parent = panel

local body = Instance.new("TextLabel")
body.Name = "Body"
body.BackgroundTransparency = 1
body.Position = UDim2.fromOffset(0, 30)
body.Size = UDim2.new(1, 0, 0, 104)
body.Font = Enum.Font.Gotham
body.TextSize = 18
body.TextColor3 = COLORS.text
body.TextXAlignment = Enum.TextXAlignment.Left
body.TextYAlignment = Enum.TextYAlignment.Top
body.TextWrapped = true
body.TextScaled = true
body.Text = ""
body.ZIndex = 1
body.Parent = panel

local bodySize = Instance.new("UITextSizeConstraint")
bodySize.MaxTextSize = 18
bodySize.MinTextSize = 12
bodySize.Parent = body

-- A transparent button over the body lets a click/tap skip the typewriter.
local skipButton = Instance.new("TextButton")
skipButton.Name = "Skip"
skipButton.BackgroundTransparency = 1
skipButton.Position = body.Position
skipButton.Size = body.Size
skipButton.Text = ""
skipButton.AutoButtonColor = false
skipButton.Selectable = false
skipButton.ZIndex = 2
skipButton.Parent = panel

local choicesFrame = Instance.new("ScrollingFrame")
choicesFrame.Name = "Choices"
choicesFrame.Position = UDim2.fromOffset(0, 140)
choicesFrame.Size = UDim2.new(1, 0, 1, -140)
choicesFrame.BackgroundTransparency = 1
choicesFrame.BorderSizePixel = 0
choicesFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
choicesFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
choicesFrame.ScrollBarThickness = 4
choicesFrame.ScrollBarImageColor3 = COLORS.muted
choicesFrame.ScrollingDirection = Enum.ScrollingDirection.Y
choicesFrame.Visible = false
choicesFrame.Parent = panel

local choicesLayout = Instance.new("UIListLayout")
choicesLayout.Padding = UDim.new(0, 6)
choicesLayout.SortOrder = Enum.SortOrder.LayoutOrder
choicesLayout.FillDirection = Enum.FillDirection.Vertical
choicesLayout.HorizontalAlignment = Enum.HorizontalAlignment.Fill
choicesLayout.Parent = choicesFrame

-- State ----------------------------------------------------------------------

local currentModel = nil
local currentNodeId = nil
local currentText = ""
local choiceCount = 0
local choiceLock = 0
local typeRun = 0
local textComplete = false
local modelConnection = nil

local choose -- forward declaration; the buttons below call it

local function clearChoices()
    for _, child in choicesFrame:GetChildren() do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    choiceCount = 0
end

local function hidePanel()
    typeRun += 1
    currentModel = nil
    currentNodeId = nil
    currentText = ""
    choiceCount = 0
    choiceLock = 0
    textComplete = false

    if modelConnection then
        modelConnection:Disconnect()
        modelConnection = nil
    end

    local selected = GuiService.SelectedObject
    if selected and selected:IsDescendantOf(panel) then
        GuiService.SelectedObject = nil
    end

    panel.Visible = false
    body.Text = ""
    clearChoices()
end

local function focusFirstChoice()
    if not UserInputService.GamepadEnabled then
        return
    end
    local first = choicesFrame:FindFirstChildWhichIsA("TextButton")
    if first then
        GuiService.SelectedObject = first
    end
end

local function revealChoices()
    choicesFrame.Visible = true
    focusFirstChoice()
end

local function finishTyping()
    if textComplete then
        return
    end
    typeRun += 1
    body.Text = currentText
    textComplete = true
    revealChoices()
end

local function makeChoiceButton(choice)
    local button = Instance.new("TextButton")
    button.Name = "Choice" .. tostring(choice.index)
    button.LayoutOrder = choice.index
    button.Size = UDim2.new(1, 0, 0, 36)
    button.BackgroundColor3 = COLORS.button
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Text = string.format("%d   %s", choice.index, choice.text)
    button.TextColor3 = COLORS.text
    button.Font = Enum.Font.Gotham
    button.TextSize = 16
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.TextTruncate = Enum.TextTruncate.AtEnd
    button.Selectable = true
    button.SelectionOrder = choice.index + 1
    button.Parent = choicesFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button

    local textPadding = Instance.new("UIPadding")
    textPadding.PaddingLeft = UDim.new(0, 12)
    textPadding.PaddingRight = UDim.new(0, 12)
    textPadding.Parent = button

    local hover = TweenService:Create(
        button,
        TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { BackgroundColor3 = COLORS.buttonHover }
    )
    local rest = TweenService:Create(
        button,
        TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { BackgroundColor3 = COLORS.button }
    )

    button.MouseEnter:Connect(function()
        hover:Play()
    end)
    button.MouseLeave:Connect(function()
        rest:Play()
    end)
    button.Activated:Connect(function()
        choose(choice.index)
    end)
end

local function refreshChoices(choices)
    clearChoices()

    if typeof(choices) ~= "table" then
        return
    end

    for _, choice in choices do
        if typeof(choice) == "table"
            and typeof(choice.text) == "string"
            and typeof(choice.index) == "number"
            and choice.index % 1 == 0
            and choice.index > 0 then
            choiceCount += 1
            makeChoiceButton(choice)
        end
    end
end

local function typeText(text)
    typeRun += 1
    local run = typeRun

    currentText = text
    body.Text = ""
    textComplete = false
    choicesFrame.Visible = false

    if text == "" then
        textComplete = true
        revealChoices()
        return
    end

    local count = utf8.len(text)
    if not count then
        body.Text = text
        textComplete = true
        revealChoices()
        return
    end

    local pieces = {}
    for index = 1, count do
        if run ~= typeRun or not panel.Visible then
            return
        end

        local start = utf8.offset(text, index)
        local stop = (utf8.offset(text, index + 1) or (#text + 1)) - 1
        pieces[#pieces + 1] = string.sub(text, start, stop)
        body.Text = table.concat(pieces)
        task.wait(TYPE_SPEED)
    end

    if run == typeRun then
        body.Text = text
        textComplete = true
        revealChoices()
    end
end

local function showDialogue(model, nodeId, text, choices)
    if typeof(model) ~= "Instance"
        or typeof(nodeId) ~= "string"
        or typeof(text) ~= "string"
        or not model:IsDescendantOf(workspace) then
        hidePanel()
        return
    end

    currentModel = model
    currentNodeId = nodeId
    choiceLock = 0

    if modelConnection then
        modelConnection:Disconnect()
    end
    modelConnection = model.AncestryChanged:Connect(function()
        if not model:IsDescendantOf(workspace) then
            hidePanel()
        end
    end)

    speaker.Text = tostring(model:GetAttribute("DisplayName") or model.Name)
    refreshChoices(choices)
    panel.Visible = true
    typeText(text)
end

-- Interaction ----------------------------------------------------------------

choose = function(index)
    if not panel.Visible
        or not currentModel
        or not currentNodeId
        or typeof(index) ~= "number"
        or index % 1 ~= 0
        or index < 1
        or index > choiceCount then
        return
    end

    if not textComplete then
        finishTyping()
        return
    end

    local now = os.clock()
    if now < choiceLock then
        return
    end

    choiceLock = now + CHOICE_LOCK
    local sentNode = currentNodeId

    choicesFrame.Visible = false
    remote:FireServer(currentModel, sentNode, index)

    -- If the server rejects the choice there is no reply; put the old choices back.
    task.delay(CHOICE_LOCK + 0.05, function()
        if panel.Visible
            and currentNodeId == sentNode
            and textComplete
            and os.clock() >= choiceLock then
            choicesFrame.Visible = true
            focusFirstChoice()
        end
    end)
end

closeButton.Activated:Connect(hidePanel)
closeButton.MouseEnter:Connect(function()
    closeButton.TextColor3 = COLORS.text
end)
closeButton.MouseLeave:Connect(function()
    closeButton.TextColor3 = COLORS.muted
end)

skipButton.Activated:Connect(function()
    if panel.Visible and not textComplete then
        finishTyping()
    end
end)

remote.OnClientEvent:Connect(function(model, nodeId, text, choices)
    if model == nil or text == nil then
        hidePanel()
        return
    end
    showDialogue(model, nodeId, text, choices)
end)

local NUMBER_KEYS = {
    [Enum.KeyCode.One] = 1,
    [Enum.KeyCode.Two] = 2,
    [Enum.KeyCode.Three] = 3,
    [Enum.KeyCode.Four] = 4,
    [Enum.KeyCode.Five] = 5,
    [Enum.KeyCode.Six] = 6,
    [Enum.KeyCode.Seven] = 7,
    [Enum.KeyCode.Eight] = 8,
    [Enum.KeyCode.Nine] = 9,
}

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not panel.Visible then
        return
    end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local index = NUMBER_KEYS[input.KeyCode]
        if index then
            choose(index)
        end
    end
end)

local function watchCharacter(character)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if humanoid then
        humanoid.Died:Connect(hidePanel)
    end
end

if player.Character then
    task.spawn(watchCharacter, player.Character)
end
player.CharacterAdded:Connect(function(character)
    task.spawn(watchCharacter, character)
end)
