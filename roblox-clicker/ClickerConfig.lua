-- ModuleScript: put this in ReplicatedStorage and name it "ClickerConfig"
-- This is the only file you need to edit to change prices and gamepasses.

local Config = {}

-- Paste your Game Pass IDs here after you create them on the Creator Hub.
-- Leave a pass at 0 and its shop button is hidden.
Config.GamePasses = {
	DoubleCoins = 0, -- "2x Coins": every click gives double
	AutoClicker = 0, -- "Auto Clicker": earns coins for you every second
}

-- Upgrade: each level adds +1 coin per click
Config.UpgradeBaseCost = 10 -- cost of the first upgrade
Config.UpgradeCostGrowth = 1.5 -- each upgrade costs 1.5x the last one

Config.ClickCooldown = 0.08 -- seconds between clicks (stops autoclicker exploits)
Config.AutoClickInterval = 1 -- seconds between auto clicks

return Config
