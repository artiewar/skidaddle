-- Script: put this in ServerScriptService and name it "GameServer"
-- Handles coins, upgrades, saving and gamepasses. All money logic lives on
-- the server so players can't cheat coins in.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("ClickerConfig"))
local store = DataStoreService:GetDataStore("ClickerData_v1")

-- Remotes the client uses to talk to the server
local remotes = Instance.new("Folder")
remotes.Name = "ClickerRemotes"
remotes.Parent = ReplicatedStorage

local clickEvent = Instance.new("RemoteEvent")
clickEvent.Name = "Click"
clickEvent.Parent = remotes

local upgradeEvent = Instance.new("RemoteEvent")
upgradeEvent.Name = "BuyUpgrade"
upgradeEvent.Parent = remotes

local sessions = {} -- [player] = { coins, level, lastClick, passes, loaded }

local function upgradeCost(level)
	return math.floor(Config.UpgradeBaseCost * Config.UpgradeCostGrowth ^ level)
end

local function clickPower(s)
	local power = 1 + s.level
	if s.passes.DoubleCoins then
		power *= 2
	end
	return power
end

local function ownsPass(player, passId)
	if passId == 0 then
		return false
	end
	local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, passId)
	return ok and owns
end

-- Copy session data onto the player so the UI can show it
local function refresh(player)
	local s = sessions[player]
	if not s then
		return
	end
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		leaderstats.Coins.Value = s.coins
	end
	player:SetAttribute("ClickPower", clickPower(s))
	player:SetAttribute("UpgradeLevel", s.level)
	player:SetAttribute("UpgradeCost", upgradeCost(s.level))
	for name in pairs(Config.GamePasses) do
		player:SetAttribute("Has" .. name, s.passes[name] == true)
	end
end

local function save(player)
	local s = sessions[player]
	-- If loading failed, don't save, or we'd wipe their real progress
	if not s or not s.loaded then
		return
	end
	local ok, err = pcall(function()
		store:SetAsync("u" .. player.UserId, { coins = s.coins, level = s.level })
	end)
	if not ok then
		warn("Save failed for " .. player.Name .. ": " .. tostring(err))
	end
end

local function onPlayerAdded(player)
	local data
	local ok, err = pcall(function()
		data = store:GetAsync("u" .. player.UserId)
	end)
	if not ok then
		warn("Load failed for " .. player.Name .. ": " .. tostring(err))
	end
	data = data or {}

	local s = {
		coins = data.coins or 0,
		level = data.level or 0,
		lastClick = 0,
		passes = {},
		loaded = ok,
	}
	for name, id in pairs(Config.GamePasses) do
		s.passes[name] = ownsPass(player, id)
	end
	sessions[player] = s

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = leaderstats

	refresh(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

Players.PlayerRemoving:Connect(function(player)
	save(player)
	sessions[player] = nil
end)

game:BindToClose(function()
	for player in pairs(sessions) do
		save(player)
	end
end)

clickEvent.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if not s then
		return
	end
	local now = os.clock()
	if now - s.lastClick < Config.ClickCooldown then
		return
	end
	s.lastClick = now
	s.coins += clickPower(s)
	refresh(player)
end)

upgradeEvent.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if not s then
		return
	end
	local cost = upgradeCost(s.level)
	if s.coins >= cost then
		s.coins -= cost
		s.level += 1
		refresh(player)
	end
end)

-- When someone buys a pass in-game, give it to them straight away
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	local s = sessions[player]
	if not purchased or not s then
		return
	end
	for name, id in pairs(Config.GamePasses) do
		if id == passId then
			s.passes[name] = true
		end
	end
	refresh(player)
end)

-- Auto Clicker gamepass
task.spawn(function()
	while true do
		task.wait(Config.AutoClickInterval)
		for player, s in pairs(sessions) do
			if s.passes.AutoClicker then
				s.coins += clickPower(s)
				refresh(player)
			end
		end
	end
end)

-- Autosave every 2 minutes in case the server crashes
task.spawn(function()
	while true do
		task.wait(120)
		for player in pairs(sessions) do
			save(player)
		end
	end
end)
