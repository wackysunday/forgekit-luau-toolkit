--!strict
-- A server-managed sprint and stamina mechanic. Not a complete anti-cheat.
local Sprint = {}
type State = {stamina: number, wantsSprint: boolean, lastRequest: number, lastSync: number, exhausted: boolean}
local states: {[Player]: State} = {}

function Sprint.Init(player: Player, config)
	states[player] = {
		stamina = config.MaxStamina, wantsSprint = false,
		lastRequest = -math.huge, lastSync = 0, exhausted = false,
	}
	player:SetAttribute("Stamina", config.MaxStamina)
	player:SetAttribute("MaxStamina", config.MaxStamina)
end

function Sprint.Request(player: Player, enabled: boolean)
	local state = states[player]
	if not state or typeof(enabled) ~= "boolean" then return end
	local now = os.clock()
	-- Never drop release events; throttle repeated start requests.
	if enabled and now - state.lastRequest < 0.1 then return end
	state.lastRequest = now
	state.wantsSprint = enabled
end

function Sprint.Reset(player: Player, config)
	local state = states[player]
	if not state then return end
	state.stamina = config.MaxStamina
	state.wantsSprint = false
	state.exhausted = false
	player:SetAttribute("Stamina", state.stamina)
end

function Sprint.Step(dt: number, config)
	for player, state in pairs(states) do
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if not humanoid or humanoid.Health <= 0 then continue end
		local root = humanoid.RootPart
		local velocity = if root then root.AssemblyLinearVelocity else Vector3.zero
		local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 1
		if state.stamina <= 0 then state.exhausted = true end
		if state.exhausted and state.stamina >= config.MaxStamina * 0.25 then state.exhausted = false end
		local active = state.wantsSprint and not state.exhausted and state.stamina > 0
		humanoid.WalkSpeed = if active then config.SprintSpeed else config.WalkSpeed
		local delta = if active and moving then -config.StaminaDrain else config.StaminaRecovery
		state.stamina = math.clamp(state.stamina + delta * math.min(dt, 0.25), 0, config.MaxStamina)
		state.lastSync += dt
		if state.lastSync >= 0.15 then
			state.lastSync = 0
			player:SetAttribute("Stamina", math.floor(state.stamina + 0.5))
		end
	end
end

function Sprint.Cleanup(player: Player)
	states[player] = nil
end

return Sprint
