--!strict
-- Session-only inventory. Call these methods from other server scripts.
local Inventory = {}
local MAX_COUNT = 999
local items: {[Player]: {[string]: number}} = {}

function Inventory.Init(player: Player)
	items[player] = {}
end

function Inventory.Count(player: Player, id: string): number
	return if items[player] then items[player][id] or 0 else 0
end

function Inventory.Add(player: Player, id: string, amount: number): boolean
	local bag = items[player]
	if not bag or amount < 1 or amount % 1 ~= 0 then return false end
	local nextCount = (bag[id] or 0) + amount
	if nextCount > MAX_COUNT then return false end
	bag[id] = nextCount
	player:SetAttribute("Item_" .. id, nextCount)
	return true
end

function Inventory.Remove(player: Player, id: string, amount: number): boolean
	local bag = items[player]
	if not bag or amount < 1 or amount % 1 ~= 0 then return false end
	local nextCount = (bag[id] or 0) - amount
	if nextCount < 0 then return false end
	bag[id] = nextCount
	player:SetAttribute("Item_" .. id, nextCount)
	return true
end

function Inventory.Cleanup(player: Player)
	items[player] = nil
end

return Inventory
