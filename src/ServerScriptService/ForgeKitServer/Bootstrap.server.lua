--!strict
-- Drop-in demo. Creates a guide, shop, collectibles, and server-owned state.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local folder = ReplicatedStorage:WaitForChild("ForgeKit")
local Config = require(folder:WaitForChild("Config"))
local Inventory = require(script.Parent:WaitForChild("Inventory"))
local Economy = require(script.Parent:WaitForChild("Economy"))
local Quest = require(script.Parent:WaitForChild("Quest"))
local Sprint = require(script.Parent:WaitForChild("Sprint"))

local function remote(name: string): RemoteEvent
	local existing = folder:FindFirstChild(name)
	if existing then
		assert(existing:IsA("RemoteEvent"), "ForgeKit remote name conflict: " .. name)
		return existing
	end
	local event = Instance.new("RemoteEvent")
	event.Name = name
	event.Parent = folder
	return event
end

local sprintEvent = remote("SprintRequest")
local potionEvent = remote("UsePotion")
local dialogueEvent = remote("Dialogue")
local function tell(player: Player, title: string, message: string)
	dialogueEvent:FireClient(player, title, message)
end

local lastPotion: {[Player]: number} = {}
local initialized: {[Player]: boolean} = {}
local function init(player: Player)
	if initialized[player] then return end
	initialized[player] = true
	Inventory.Init(player)
	player:SetAttribute("Item_Potion", 0)
	Economy.Init(player, Config.StartingCoins)
	Quest.Init(player, Config.QuestTarget)
	Sprint.Init(player, Config)
	player.CharacterAdded:Connect(function()
		Sprint.Reset(player, Config)
	end)
end
Players.PlayerAdded:Connect(init)
Players.PlayerRemoving:Connect(function(player)
	Inventory.Cleanup(player)
	Economy.Cleanup(player)
	Quest.Cleanup(player)
	Sprint.Cleanup(player)
	lastPotion[player] = nil
	initialized[player] = nil
end)
for _, player in ipairs(Players:GetPlayers()) do init(player) end

sprintEvent.OnServerEvent:Connect(function(player, enabled)
	if typeof(enabled) == "boolean" then Sprint.Request(player, enabled) end
end)
RunService.Heartbeat:Connect(function(dt) Sprint.Step(dt, Config) end)

potionEvent.OnServerEvent:Connect(function(player)
	local now = os.clock()
	if now - (lastPotion[player] or -math.huge) < 0.5 then return end
	lastPotion[player] = now
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not humanoid or humanoid.Health <= 0 or humanoid.Health >= humanoid.MaxHealth then
		tell(player, "Inventory", "You don't need a potion right now.")
		return
	end
	if Inventory.Remove(player, "Potion", 1) then
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + Config.PotionHeal)
		tell(player, "Inventory", "Health restored.")
	else
		tell(player, "Inventory", "No potions in your bag.")
	end
end)

local demo = Instance.new("Folder")
demo.Name = "ForgeKitDemo"
demo.Parent = workspace
local spawnPart = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
local origin = if spawnPart then spawnPart.Position + Vector3.new(0, 2, 0) else Vector3.new(0, 3, 0)

local function interact(name: string, offset: Vector3, color: Color3, action: string, handler: (Player) -> ())
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.new(3, 3, 3)
	part.Anchored = true
	part.Position = origin + offset
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = demo
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = name
	prompt.ActionText = action
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	local recent: {[number]: number} = {}
	prompt.Triggered:Connect(function(player)
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if not initialized[player] or not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then return end
		if (root.Position - part.Position).Magnitude > prompt.MaxActivationDistance + 2 then return end
		local now = os.clock()
		if now - (recent[player.UserId] or -math.huge) < 0.5 then return end
		recent[player.UserId] = now
		handler(player)
	end)
	Players.PlayerRemoving:Connect(function(player) recent[player.UserId] = nil end)
end

interact("Guide", Vector3.new(8, 0, 0), Color3.fromRGB(117, 181, 255), "Talk", function(player)
	if Quest.Claim(player, function() return Economy.Credit(player, Config.QuestReward) end) then
		tell(player, "Guide", "Great work! You earned " .. Config.QuestReward .. " coins.")
	elseif player:GetAttribute("QuestClaimed") then
		tell(player, "Guide", "Thanks for helping the village!")
	elseif Quest.Start(player) then
		tell(player, "Guide", "Collect " .. Config.QuestTarget .. " crystals, then return to me.")
	else
		tell(player, "Guide", "Keep looking for crystals around the village.")
	end
end)

interact("Potion Shop", Vector3.new(-8, 0, 0), Color3.fromRGB(255, 193, 109), "Buy potion: " .. Config.PotionPrice, function(player)
	if Inventory.Count(player, "Potion") >= 999 then
		tell(player, "Shop", "Your bag is full.")
		return
	end
	if not Economy.Spend(player, Config.PotionPrice) then
		tell(player, "Shop", "Not enough coins.")
		return
	end
	if not Inventory.Add(player, "Potion", 1) then
		Economy.Credit(player, Config.PotionPrice)
		tell(player, "Shop", "Could not add the potion.")
		return
	end
	tell(player, "Shop", "Potion added to your inventory.")
end)

for i = 1, Config.QuestTarget do
	local angle = (i - 1) / Config.QuestTarget * math.pi * 2
	local offset = Vector3.new(math.cos(angle) * 18, 0, math.sin(angle) * 18)
	interact("Crystal " .. i, offset, Config.Accent, "Collect", function(player)
		if Quest.Collect(player, tostring(i)) then
			tell(player, "Quest", "Crystal collected! Return to the guide when you're done.")
		else
			tell(player, "Quest", "Talk to the guide first, or find another crystal.")
		end
	end)
end
