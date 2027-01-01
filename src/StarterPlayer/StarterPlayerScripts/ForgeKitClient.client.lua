--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local folder = ReplicatedStorage:WaitForChild("ForgeKit")
local Config = require(folder:WaitForChild("Config"))
local Widgets = require(folder:WaitForChild("Widgets"))
local sprintEvent = folder:WaitForChild("SprintRequest") :: RemoteEvent
local potionEvent = folder:WaitForChild("UsePotion") :: RemoteEvent
local dialogueEvent = folder:WaitForChild("Dialogue") :: RemoteEvent

local hud = Instance.new("ScreenGui")
hud.Name = "ForgeKitHUD"
hud.ResetOnSpawn = false
hud.Parent = player:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(236, 190)
panel.Position = UDim2.fromOffset(16, 70)
panel.BackgroundColor3 = Color3.fromRGB(22, 28, 36)
panel.Parent = hud
Widgets.Round(panel, 12)
local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 10)
padding.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = panel
local coins = Widgets.Label(panel, "Coins: 0", UDim2.new(1, 0, 0, 22))
local stamina = Widgets.Label(panel, "Stamina", UDim2.new(1, 0, 0, 19))
local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 8)
bar.BackgroundColor3 = Color3.fromRGB(52, 64, 74)
bar.ClipsDescendants = true
bar.Parent = panel
Widgets.Round(bar, 4)
local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(1, 1)
fill.BackgroundColor3 = Config.Accent
fill.Parent = bar
Widgets.Round(fill, 4)
local quest = Widgets.Label(panel, "Quest: talk to guide", UDim2.new(1, 0, 0, 22))
local potion = Widgets.Button(panel, "Use potion (0)", Config.Accent)
potion.Activated:Connect(function() potionEvent:FireServer() end)

local message = Instance.new("TextLabel")
message.AnchorPoint = Vector2.new(0.5, 1)
message.Position = UDim2.new(0.5, 0, 1, -80)
message.Size = UDim2.new(0.86, 0, 0, 92)
local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(540, 92)
sizeLimit.Parent = message
message.Visible = false
message.TextWrapped = true
message.TextSize = 17
message.Font = Enum.Font.GothamMedium
message.TextColor3 = Color3.fromRGB(236, 240, 245)
message.BackgroundColor3 = Color3.fromRGB(22, 28, 36)
message.Parent = hud
Widgets.Round(message, 12)
local messageId = 0
dialogueEvent.OnClientEvent:Connect(function(title, body)
	messageId += 1
	local id = messageId
	message.Text = tostring(title) .. "\n" .. tostring(body)
	message.Visible = true
	task.delay(5, function()
		if id == messageId then message.Visible = false end
	end)
end)

local function update()
	local value = player:GetAttribute("Stamina") or Config.MaxStamina
	local maximum = player:GetAttribute("MaxStamina") or Config.MaxStamina
	coins.Text = "Coins: " .. tostring(player:GetAttribute("Coins") or 0)
	stamina.Text = "Stamina: " .. tostring(value) .. " / " .. tostring(maximum)
	fill.Size = UDim2.fromScale(math.clamp(value / math.max(maximum, 1), 0, 1), 1)
	potion.Text = "Use potion (" .. tostring(player:GetAttribute("Item_Potion") or 0) .. ")"
	if player:GetAttribute("QuestClaimed") then
		quest.Text = "Quest: complete!"
	elseif player:GetAttribute("QuestActive") then
		quest.Text = "Crystals: " .. tostring(player:GetAttribute("QuestCount")) .. " / " .. tostring(player:GetAttribute("QuestTarget"))
	else
		quest.Text = "Quest: talk to guide"
	end
end
for _, name in ipairs({"Stamina", "MaxStamina", "Coins", "Item_Potion", "QuestActive", "QuestCount", "QuestTarget", "QuestClaimed"}) do
	player:GetAttributeChangedSignal(name):Connect(update)
end
update()

local function sprintAction(_, state: Enum.UserInputState)
	if state == Enum.UserInputState.Begin then sprintEvent:FireServer(true)
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then sprintEvent:FireServer(false) end
	return Enum.ContextActionResult.Sink
end
ContextActionService:BindAction("ForgeKitSprint", sprintAction, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
ContextActionService:SetTitle("ForgeKitSprint", "Sprint")
ContextActionService:SetPosition("ForgeKitSprint", UDim2.new(1, -120, 1, -190))
UserInputService.WindowFocusReleased:Connect(function() sprintEvent:FireServer(false) end)
player.CharacterAdded:Connect(function() sprintEvent:FireServer(false) end)
