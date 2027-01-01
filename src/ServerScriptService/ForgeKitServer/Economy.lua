--!strict
-- Coins and prices live on the server; no real-money transactions.
local Economy = {}
local balances: {[Player]: number} = {}
local LIMIT = 1000000

function Economy.Init(player: Player, startingCoins: number)
	balances[player] = math.clamp(math.floor(startingCoins), 0, LIMIT)
	player:SetAttribute("Coins", balances[player])
end

function Economy.Balance(player: Player): number
	return balances[player] or 0
end

local function valid(amount: number): boolean
	return amount > 0 and amount <= LIMIT and amount % 1 == 0
end

function Economy.Credit(player: Player, amount: number): boolean
	if balances[player] == nil or not valid(amount) then return false end
	if balances[player] + amount > LIMIT then return false end
	balances[player] += amount
	player:SetAttribute("Coins", balances[player])
	return true
end

function Economy.Spend(player: Player, amount: number): boolean
	if balances[player] == nil or not valid(amount) then return false end
	if balances[player] < amount then return false end
	balances[player] -= amount
	player:SetAttribute("Coins", balances[player])
	return true
end

function Economy.Cleanup(player: Player)
	balances[player] = nil
end

return Economy
