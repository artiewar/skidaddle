-- LocalScript: put this in StarterPlayer > StarterPlayerScripts and name it "ClickerUI"
-- Builds the whole on-screen UI in code, so you don't have to make any GUI by hand.

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("ClickerConfig"))
local remotes = ReplicatedStorage:WaitForChild("ClickerRemotes")
local clickEvent = remotes:WaitForChild("Click")
local upgradeEvent = remotes:WaitForChild("BuyUpgrade")

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
end

local function makeButton(parent, text, color, size, position)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = position
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.Text = text
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b)
	return b
end

local gui = Instance.new("ScreenGui")
gui.Name = "ClickerGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Coins display
local coinsLabel = Instance.new("TextLabel")
coinsLabel.Size = UDim2.fromScale(0.4, 0.08)
coinsLabel.Position = UDim2.fromScale(0.5, 0.08)
coinsLabel.AnchorPoint = Vector2.new(0.5, 0.5)
coinsLabel.BackgroundTransparency = 1
coinsLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
coinsLabel.TextStrokeTransparency = 0
coinsLabel.Font = Enum.Font.FredokaOne
coinsLabel.TextScaled = true
coinsLabel.Text = "Coins: 0"
coinsLabel.Parent = gui

-- Big click button
local clickButton = makeButton(gui, "CLICK!", Color3.fromRGB(255, 140, 0), UDim2.fromScale(0.22, 0.22), UDim2.fromScale(0.5, 0.45))
local ratio = Instance.new("UIAspectRatioConstraint")
ratio.Parent = clickButton
corner(clickButton, 999)

local baseSize = clickButton.Size
clickButton.Activated:Connect(function()
	clickEvent:FireServer()
	clickButton.Size = UDim2.new(baseSize.X.Scale * 0.9, 0, baseSize.Y.Scale * 0.9, 0)
	TweenService:Create(clickButton, TweenInfo.new(0.12), { Size = baseSize }):Play()
end)

-- Upgrade button
local upgradeButton = makeButton(gui, "Upgrade", Color3.fromRGB(60, 170, 90), UDim2.fromScale(0.3, 0.08), UDim2.fromScale(0.5, 0.7))
upgradeButton.Activated:Connect(function()
	upgradeEvent:FireServer()
end)

-- Gamepass shop (bottom right)
local shop = Instance.new("Frame")
shop.Size = UDim2.fromScale(0.2, 0.22)
shop.Position = UDim2.fromScale(0.88, 0.82)
shop.AnchorPoint = Vector2.new(0.5, 0.5)
shop.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
shop.BackgroundTransparency = 0.2
shop.Parent = gui
corner(shop)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0.05, 0)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Parent = shop

local passLabels = {
	DoubleCoins = "2x Coins",
	AutoClicker = "Auto Clicker",
}
local passButtons = {}

for name, id in pairs(Config.GamePasses) do
	if id ~= 0 then
		local b = makeButton(shop, passLabels[name] or name, Color3.fromRGB(0, 120, 255), UDim2.fromScale(0.9, 0.4), UDim2.new())
		b.AnchorPoint = Vector2.zero
		b.Activated:Connect(function()
			if not player:GetAttribute("Has" .. name) then
				MarketplaceService:PromptGamePassPurchase(player, id)
			end
		end)
		passButtons[name] = b
	end
end
shop.Visible = next(passButtons) ~= nil

local function update()
	local leaderstats = player:FindFirstChild("leaderstats")
	local coins = leaderstats and leaderstats:FindFirstChild("Coins")
	coinsLabel.Text = "Coins: " .. (coins and coins.Value or 0)

	local power = player:GetAttribute("ClickPower") or 1
	local cost = player:GetAttribute("UpgradeCost") or Config.UpgradeBaseCost
	upgradeButton.Text = ("Upgrade (+1 per click) - %d coins"):format(cost)
	clickButton.Text = ("CLICK!\n+%d"):format(power)

	for name, b in pairs(passButtons) do
		if player:GetAttribute("Has" .. name) then
			b.Text = (passLabels[name] or name) .. " ✓"
			b.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
		end
	end
end

player.AttributeChanged:Connect(update)
local leaderstats = player:WaitForChild("leaderstats")
leaderstats:WaitForChild("Coins").Changed:Connect(update)
update()
