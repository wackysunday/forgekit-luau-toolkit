--!strict
-- One sample quest. Only server-controlled crystal prompts award progress.
local Quest = {}
type State = {count: number, target: number, claimed: boolean, active: boolean, visited: {[string]: boolean}}
local states: {[Player]: State} = {}

local function sync(player: Player, state: State)
	player:SetAttribute("QuestActive", state.active)
	player:SetAttribute("QuestCount", state.count)
	player:SetAttribute("QuestTarget", state.target)
	player:SetAttribute("QuestClaimed", state.claimed)
end

function Quest.Init(player: Player, target: number)
	local state: State = {count = 0, target = target, claimed = false, active = false, visited = {}}
	states[player] = state
	sync(player, state)
end

function Quest.Start(player: Player): boolean
	local state = states[player]
	if not state or state.active or state.claimed then return false end
	state.active = true
	sync(player, state)
	return true
end

function Quest.Collect(player: Player, crystalId: string): boolean
	local state = states[player]
	if not state or not state.active or state.claimed or state.visited[crystalId] or state.count >= state.target then
		return false
	end
	state.visited[crystalId] = true
	state.count += 1
	sync(player, state)
	return true
end

function Quest.Claim(player: Player, grantReward: () -> boolean): boolean
	local state = states[player]
	if not state or not state.active or state.claimed or state.count < state.target then return false end
	-- The callback must be a non-yielding, server-controlled reward function.
	if not grantReward() then return false end
	state.claimed = true
	state.active = false
	sync(player, state)
	return true
end

function Quest.Cleanup(player: Player)
	states[player] = nil
end

return Quest
