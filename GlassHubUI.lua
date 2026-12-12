local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("GlassHub")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "GlassHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function addCorner(target, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = target
	return corner
end

local function addGradient(target, color1, color2, rotation)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(color1, color2)
	gradient.Rotation = rotation or 90
	gradient.Parent = target
	return gradient
end

local function addStroke(target, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.65
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target
	return stroke
end

local function animate(target, duration, properties)
	local tw = TweenService:Create(
		target,
		TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		properties
	)
	tw:Play()
	return tw
end

local Themes = {
	Neon = {
		Bg1 = Color3.fromRGB(22, 25, 36),
		Bg2 = Color3.fromRGB(12, 14, 22),
		Glass = Color3.fromRGB(35, 40, 58),
		Btn = Color3.fromRGB(42, 48, 68),
		Hover = Color3.fromRGB(54, 62, 88),
		Acc1 = Color3.fromRGB(95, 115, 255),
		Acc2 = Color3.fromRGB(165, 85, 255),
		TextActive = Color3.fromRGB(145, 165, 255)
	},
	Cyan = {
		Bg1 = Color3.fromRGB(16, 28, 36),
		Bg2 = Color3.fromRGB(10, 16, 22),
		Glass = Color3.fromRGB(26, 44, 56),
		Btn = Color3.fromRGB(32, 54, 68),
		Hover = Color3.fromRGB(42, 70, 88),
		Acc1 = Color3.fromRGB(45, 200, 255),
		Acc2 = Color3.fromRGB(60, 130, 255),
		TextActive = Color3.fromRGB(110, 225, 255)
	},
	Mono25 = {
		Bg1 = Color3.fromRGB(24, 24, 26),
		Bg2 = Color3.fromRGB(12, 12, 14),
		Glass = Color3.fromRGB(38, 38, 42),
		Btn = Color3.fromRGB(46, 46, 52),
		Hover = Color3.fromRGB(62, 62, 70),
		Acc1 = Color3.fromRGB(235, 235, 240),
		Acc2 = Color3.fromRGB(145, 145, 155),
		TextActive = Color3.fromRGB(245, 245, 250)
	}
}

local C = {}
for k, v in pairs(Themes.Neon) do
	C[k] = v
end

local glassAlpha = 0.22
local hooks = {
	grads = {},
	strokes = {},
	mainBg = nil,
	mainGrad = nil,
	activeTabBtn = nil
}

-- Уведомления
local notifHolder = Instance.new("Frame")
notifHolder.Size = UDim2.new(0, 260, 1, -24)
notifHolder.Position = UDim2.new(1, -272, 0, 12)
notifHolder.BackgroundTransparency = 1
notifHolder.Parent = gui

local notifLayout = Instance.new("UIListLayout")
notifLayout.Padding = UDim.new(0, 8)
notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
notifLayout.Parent = notifHolder

local function notify(head, msg, duration)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 56)
	card.BackgroundColor3 = C.Bg1
	card.BackgroundTransparency = 0.14
	card.ClipsDescendants = true
	card.Parent = notifHolder
	addCorner(card, 10)
	local cardStroke = addStroke(card, C.Acc1, 1.2, 0.35)

	local scale = Instance.new("UIScale")
	scale.Scale = 0.85
	scale.Parent = card

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.new(0, 3, 1, -12)
	accentBar.Position = UDim2.new(0, 6, 0, 6)
	accentBar.BackgroundColor3 = Color3.new(1, 1, 1)
	accentBar.Parent = card
	addCorner(accentBar, 2)
	addGradient(accentBar, C.Acc1
