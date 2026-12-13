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
	addGradient(accentBar, C.Acc1, C.Acc2, 90)

	local headLabel = Instance.new("TextLabel")
	headLabel.Size = UDim2.new(1, -22, 0, 18)
	headLabel.Position = UDim2.new(0, 16, 0, 6)
	headLabel.BackgroundTransparency = 1
	headLabel.Text = tostring(head or "GlassHub")
	headLabel.TextColor3 = Color3.new(1, 1, 1)
	headLabel.TextXAlignment = Enum.TextXAlignment.Left
	headLabel.Font = Enum.Font.GothamBold
	headLabel.TextSize = 13
	headLabel.Parent = card

	local msgLabel = Instance.new("TextLabel")
	msgLabel.Size = UDim2.new(1, -22, 0, 22)
	msgLabel.Position = UDim2.new(0, 16, 0, 25)
	msgLabel.BackgroundTransparency = 1
	msgLabel.Text = tostring(msg or "")
	msgLabel.TextColor3 = Color3.fromRGB(205, 212, 232)
	msgLabel.TextXAlignment = Enum.TextXAlignment.Left
	msgLabel.Font = Enum.Font.Gotham
	msgLabel.TextSize = 12
	msgLabel.Parent = card

	animate(scale, 0.18, {Scale = 1})

	task.delay(duration or 2.6, function()
		if not card or not card.Parent then
			return
		end
		animate(scale, 0.16, {Scale = 0.85})
		animate(card, 0.16, {BackgroundTransparency = 1})
		animate(cardStroke, 0.16, {Transparency = 1})
		animate(headLabel, 0.16, {TextTransparency = 1})
		animate(msgLabel, 0.16, {TextTransparency = 1})
		task.wait(0.18)
		if card and card.Parent then
			card:Destroy()
		end
	end)
end

local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.new(0, 310, 0, 115)
loadFrame.Position = UDim2.new(0.5, -155, 0.5, -57)
loadFrame.BackgroundColor3 = Color3.new(1, 1, 1)
loadFrame.BackgroundTransparency = 0.2
loadFrame.Parent = gui
addCorner(loadFrame, 12)
addGradient(loadFrame, C.Bg1, C.Bg2, 135)
addStroke(loadFrame, C.Acc1, 1.2, 0.45)

local authorLabel = Instance.new("TextLabel")
authorLabel.Size = UDim2.new(1, 0, 0, 36)
authorLabel.Position = UDim2.new(0, 0, 0, 12)
authorLabel.BackgroundTransparency = 1
authorLabel.Text = "by qjy_25"
authorLabel.TextColor3 = Color3.new(1, 1, 1)
authorLabel.Font = Enum.Font.GothamBlack
authorLabel.TextSize = 23
authorLabel.Parent = loadFrame
addGradient(authorLabel, C.Acc1, C.Acc2, 0)

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(1, 0, 0, 20)
statusText.Position = UDim2.new(0, 0, 0, 50)
statusText.BackgroundTransparency = 1
statusText.Text = "Загрузка интерфейса..."
statusText.TextColor3 = Color3.fromRGB(210, 218, 240)
statusText.Font = Enum.Font.GothamMedium
statusText.TextSize = 13
statusText.Parent = loadFrame

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0.84, 0, 0, 10)
barBg.Position = UDim2.new(0.08, 0, 0, 82)
barBg.BackgroundColor3 = C.Glass
barBg.BackgroundTransparency = 0.45
barBg.Parent = loadFrame
addCorner(barBg, 5)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.new(1, 1, 1)
barFill.Parent = barBg
addCorner(barFill, 5)
addGradient(barFill, C.Acc1, C.Acc2, 0)

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 52, 0, 52)
openBtn.Position = UDim2.new(0, 16, 0.5, -26)
openBtn.BackgroundColor3 = C.Bg1
openBtn.BackgroundTransparency = 0.12
openBtn.Text = "25"
openBtn.TextColor3 = Color3.new(1, 1, 1)
openBtn.Font = Enum.Font.GothamBlack
openBtn.TextSize = 21
openBtn.Visible = false
openBtn.AutoButtonColor = false
openBtn.Parent = gui
addCorner(openBtn, 13)

local openStroke = addStroke(openBtn, C.Acc1, 1.6, 0.25)
local openGrad = addGradient(openBtn, C.Bg1, C.Bg2, 135)
table.insert(hooks.strokes, openStroke)
table.insert(hooks.grads, openGrad)

local openScale = Instance.new("UIScale")
openScale.Scale = 1
openScale.Parent = openBtn

openBtn.MouseEnter:Connect(function()
	animate(openScale, 0.14, {Scale = 1.07})
	animate(openStroke, 0.14, {Transparency = 0})
end)
openBtn.MouseLeave:Connect(function()
	animate(openScale, 0.14, {Scale = 1})
	animate(openStroke, 0.14, {Transparency = 0.25})
end)

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 460, 0, 290)
main.Position = UDim2.new(0.5, -230, 0.5, -145)
main.BackgroundColor3 = Color3.new(1, 1, 1)
main.BackgroundTransparency = glassAlpha
main.Visible = false
main.ClipsDescendants = true
main.Parent = gui
addCorner(main, 14)

local mainGrad = addGradient(main, C.Bg1, C.Bg2, 135)
local mainStroke = addStroke(main, C.Acc1, 1.3, 0.45)
hooks.mainBg = main
hooks.mainGrad = mainGrad
table.insert(hooks.strokes, mainStroke)

local mainScale = Instance.new("UIScale")
mainScale.Scale = 0.92
mainScale.Parent = main

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, -14, 0, 38)
topBar.Position = UDim2.new(0, 7, 0, 7)
topBar.BackgroundColor3 = C.Glass
topBar.BackgroundTransparency = 0.35
topBar.Parent = main
addCorner(topBar, 9)
addStroke(topBar, Color3.new(1, 1, 1), 1, 0.88)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(0, 155, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "HUB // by qjy_25"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.Parent = topBar

local infoBadge = Instance.new("Frame")
infoBadge.Size = UDim2.new(0, 195, 0, 24)
infoBadge.Position = UDim2.new(1, -264, 0.5, -12)
infoBadge.BackgroundColor3 = C.Bg2
infoBadge.BackgroundTransparency = 0.35
infoBadge.Parent = topBar
addCorner(infoBadge, 6)
addStroke(infoBadge, Color3.new(1, 1, 1), 1, 0.9)

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -12, 1, 0)
infoLabel.Position = UDim2.new(0, 6, 0, 0)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "@" .. player.Name .. "  •  60 FPS"
infoLabel.TextColor3 = Color3.fromRGB(195, 205, 228)
infoLabel.Font = Enum.Font.GothamMedium
infoLabel.TextSize = 11
infoLabel.TextTruncate = Enum.TextTruncate.AtEnd
infoLabel.Parent = infoBadge

task.spawn(function()
	local frameCount = 0
	local lastTime = os.clock()
	local stepConn = RunService.RenderStepped:Connect(function()
		frameCount += 1
	end)
	while gui and gui.Parent do
		task.wait(0.5)
		local now = os.clock()
		local elapsed = math.max(now - lastTime, 0.001)
		local fps = math.floor((frameCount / elapsed) + 0.5)
		frameCount = 0
		lastTime = now
		if infoLabel and infoLabel.Parent then
			infoLabel.Text = "@" .. player.Name .. "  •  " .. fps .. " FPS"
		end
	end
	if stepConn then
		stepConn:Disconnect()
	end
end)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 24)
minBtn.Position = UDim2.new(1, -60, 0.5, -12)
minBtn.BackgroundColor3 = C.Btn
minBtn.BackgroundTransparency = 0.25
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.AutoButtonColor = false
minBtn.Parent = topBar
addCorner(minBtn, 6)

local clsBtn = Instance.new("TextButton")
clsBtn.Size = UDim2.new(0, 26, 0, 24)
clsBtn.Position = UDim2.new(1, -30, 0.5, -12)
clsBtn.BackgroundColor3 = Color3.fromRGB(215, 65, 80)
clsBtn.BackgroundTransparency = 0.2
clsBtn.Text = "X"
clsBtn.TextColor3 = Color3.new(1, 1, 1)
clsBtn.Font = Enum.Font.GothamBold
clsBtn.TextSize = 12
clsBtn.AutoButtonColor = false
clsBtn.Parent = topBar
addCorner(clsBtn, 6)

local function makeDraggable(handle, target)
	local dragging = false
	local dragStart = nil
	local startPos = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(topBar, main)
makeDraggable(openBtn, openBtn)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -52)
body.Position = UDim2.new(0, 0, 0, 52)
body.BackgroundTransparency = 1
body.Parent = main

local side = Instance.new("ScrollingFrame")
side.Size = UDim2.new(0, 122, 1, -8)
side.Position = UDim2.new(0, 7, 0, 0)
side.BackgroundColor3 = C.Glass
side.BackgroundTransparency = 0.55
side.BorderSizePixel = 0
side.ScrollBarThickness = 2
side.Parent = body
addCorner(side, 9)
addStroke(side, Color3.new(1, 1, 1), 1, 0.9)

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 6)
sidePad.PaddingBottom = UDim.new(0, 6)
sidePad.PaddingLeft = UDim.new(0, 6)
sidePad.PaddingRight = UDim.new(0, 6)
sidePad.Parent = side

local sideList = Instance.new("UIListLayout")
sideList.Padding = UDim.new(0, 6)
sideList.Parent = side
sideList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	side.CanvasSize = UDim2.new(0, 0, 0, sideList.AbsoluteContentSize.Y + 12)
end)

local pages = Instance.new("Frame")
pages.Size = UDim2.new(1, -144, 1, -8)
pages.Position = UDim2.new(0, 137, 0, 0)
pages.BackgroundTransparency = 1
pages.Parent = body

local isBusy = false

local function openWindow()
	if isBusy or main.Visible then
		return
	end
	isBusy = true
	openBtn.Visible = false
	mainScale.Scale = 0.92
	main.Visible = true
	animate(mainScale, 0.18, {Scale = 1})
	task.wait(0.18)
	isBusy = false
end

local function closeWindow()
	if isBusy or not main.Visible then
		return
	end
	isBusy = true
	animate(mainScale, 0.15, {Scale = 0.92})
	task.wait(0.15)
	main.Visible = false
	openScale.Scale = 0.85
	openBtn.Visible = true
	animate(openScale, 0.16, {Scale = 1})
	isBusy = false
end

local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	minBtn.Text = minimized and "+" or "-"
	if minimized then
		body.Visible = false
		animate(main, 0.18, {Size = UDim2.new(0, 460, 0, 52)})
	else
		animate(main, 0.18, {Size = UDim2.new(0, 460, 0, 290)})
		task.delay(0.12, function()
			if not minimized then
				body.Visible = true
			end
		end)
	end
end)

clsBtn.MouseButton1Click:Connect(closeWindow)
openBtn.MouseButton1Click:Connect(openWindow)

UIS.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.Backquote then
		if main.Visible then
			closeWindow()
		elseif openBtn.Visible then
			openWindow()
		end
	end
end)

local tabs = {}
local isFirstTab = true

local function addTab(tabName)
	local safeName = tostring(tabName or "Tab")

	local tabBtn = Instance.new("TextButton")
	tabBtn.Size = UDim2.new(1, 0, 0, 32)
	tabBtn.BackgroundColor3 = isFirstTab and C.Acc1 or C.Btn
	tabBtn.BackgroundTransparency = isFirstTab and 0.18 or 0.45
	tabBtn.Text = safeName
	tabBtn.TextColor3 = Color3.new(1, 1, 1)
	tabBtn.Font = Enum.Font.GothamBold
	tabBtn.TextSize = 12
	tabBtn.AutoButtonColor = false
	tabBtn.Parent = side
	addCorner(tabBtn, 7)

	local tabStroke = addStroke(tabBtn, Color3.new(1, 1, 1), 1, isFirstTab and 0.75 or 0.92)

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 2
	page.Visible = isFirstTab
	page.Parent = pages

	local pageList = Instance.new("UIListLayout")
	pageList.Padding = UDim.new(0, 7)
	pageList.Parent = page
	pageList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0, 0, 0, pageList.AbsoluteContentSize.Y + 8)
	end)

	local tabEntry = {
		button = tabBtn,
		page = page,
		stroke = tabStroke,
		active = isFirstTab
	}
	table.insert(tabs, tabEntry)

	if isFirstTab then
		hooks.activeTabBtn = tabBtn
		isFirstTab = false
	end

	tabBtn.MouseEnter:Connect(function()
		if not tabEntry.active then
			animate(tabBtn, 0.12, {BackgroundColor3 = C.Hover, BackgroundTransparency = 0.3})
		end
	end)

	tabBtn.MouseLeave:Connect(function()
		if not tabEntry.active then
			animate(tabBtn, 0.12, {BackgroundColor3 = C.Btn, BackgroundTransparency = 0.45})
		end
	end)

	tabBtn.MouseButton1Click:Connect(function()
		for _, item in ipairs(tabs) do
			item.active = false
			item.page.Visible = false
			animate(item.button, 0.15, {BackgroundColor3 = C.Btn, BackgroundTransparency = 0.45})
			animate(item.stroke, 0.15, {Transparency = 0.92})
		end
		tabEntry.active = true
		page.Visible = true
		hooks.activeTabBtn = tabBtn
		animate(tabBtn, 0.15, {BackgroundColor3 = C.Acc1, BackgroundTransparency = 0.18})
		animate(tabStroke, 0.15, {Transparency = 0.72})
	end)

	local tabApi = {}

	function tabApi:AddButton(text, callback)
		local safeText = tostring(text or "Button")
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -4, 0, 36)
		btn.BackgroundColor3 = C.Btn
		btn.BackgroundTransparency = 0.35
		btn.Text = "   " .. safeText
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Font = Enum.Font.GothamMedium
		btn.TextSize = 13
		btn.AutoButtonColor = false
		btn.Parent = page
		addCorner(btn, 8)
		local btnStroke = addStroke(btn, Color3.new(1, 1, 1), 1, 0.9)

		btn.MouseEnter:Connect(function()
			animate(btn, 0.12, {BackgroundColor3 = C.Hover, BackgroundTransparency = 0.22})
			animate(btnStroke, 0.12, {Transparency = 0.78})
		end)
		btn.MouseLeave:Connect(function()
			animate(btn, 0.12, {BackgroundColor3 = C.Btn, BackgroundTransparency = 0.35})
			animate(btnStroke, 0.12, {Transparency = 0.9})
		end)
		btn.MouseButton1Click:Connect(function()
			if type(callback) == "function" then
				pcall(callback)
			end
		end)
	end

	function tabApi:AddToggle(text, defaultState, callback)
		local safeText = tostring(text or "Toggle")
		local state = defaultState and true or false
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -4, 0, 36)
		btn.BackgroundColor3 = C.Btn
		btn.BackgroundTransparency = 0.35
		btn.Text = "   " .. safeText .. (state and " [ВКЛ]" or " [ВЫКЛ]")
		btn.TextColor3 = state and C.TextActive or Color3.new(1, 1, 1)
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Font = Enum.Font.GothamMedium
		btn.TextSize = 13
		btn.AutoButtonColor = false
		btn.Parent = page
		addCorner(btn, 8)
		local btnStroke = addStroke(btn, Color3.new(1, 1, 1), 1, 0.9)

		btn.MouseEnter:Connect(function()
			animate(btn, 0.12, {BackgroundColor3 = C.Hover, BackgroundTransparency = 0.22})
			animate(btnStroke, 0.12, {Transparency = 0.78})
		end)
		btn.MouseLeave:Connect(function()
			animate(btn, 0.12, {BackgroundColor3 = C.Btn, BackgroundTransparency = 0.35})
			animate(btnStroke, 0.12, {Transparency = 0.9})
		end)
		btn.MouseButton1Click:Connect(function()
			state = not state
			btn.Text = "   " .. safeText .. (state and " [ВКЛ]" or " [ВЫКЛ]")
			btn.TextColor3 = state and C.TextActive or Color3.new(1, 1, 1)
			if type(callback) == "function" then
				pcall(callback, state)
			end
		end)
	end

	function tabApi:AddSlider(text, minVal, maxVal, defaultVal, callback)
		local safeText = tostring(text or "Slider")
		local minNum = tonumber(minVal) or 0
		local maxNum = tonumber(maxVal) or 100
		local value = tonumber(defaultVal) or minNum

		local frame = Instance.new("Frame")
		frame.Size = UDim2.new(1, -4, 0, 46)
		frame.BackgroundColor3 = C.Btn
		frame.BackgroundTransparency = 0.35
		frame.Parent = page
		addCorner(frame, 8)
		addStroke(frame, Color3.new(1, 1, 1), 1, 0.9)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -16, 0, 20)
		label.Position = UDim2.new(0, 10, 0, 3)
		label.BackgroundTransparency = 1
		label.Text = safeText .. ": " .. tostring(value)
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 12
		label.Parent = frame

		local track = Instance.new("TextButton")
		track.Size = UDim2.new(1, -20, 0, 8)
		track.Position = UDim2.new(0, 10, 0, 30)
		track.BackgroundColor3 = C.Bg2
		track.BackgroundTransparency = 0.3
		track.Text = ""
		track.AutoButtonColor = false
		track.Parent = frame
		addCorner(track, 4)

		local span = math.max(maxNum - minNum, 1)
		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(math.clamp((value - minNum) / span, 0, 1), 0, 1, 0)
		fill.BackgroundColor3 = Color3.new(1, 1, 1)
		fill.Parent = track
		addCorner(fill, 4)
		local fillGrad = addGradient(fill, C.Acc1, C.Acc2, 0)
		table.insert(hooks.grads, fillGrad)

		local sliding = false
		local function updateSlider(input)
			local denom = maxNum - minNum
			if denom == 0 then
				return
			end
			local ratio = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			value = math.floor(minNum + (denom * ratio) + 0.5)
			fill.Size = UDim2.new(ratio, 0, 1, 0)
			label.Text = safeText .. ": " .. tostring(value)
			if type(callback) == "function" then
				pcall(callback, value)
			end
		end

		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				updateSlider(input)
			end
		end)

		UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = false
			end
		end)

		UIS.InputChanged:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateSlider(input)
			end
		end)
	end

	return tabApi
end

local function applyTheme(themeKey, displayName)
	local palette = Themes[themeKey]
	if not palette then
		return
	end

	for key, val in pairs(palette) do
		C[key] = val
	end

	if hooks.mainGrad then
		hooks.mainGrad.Color = ColorSequence.new(C.Bg1, C.Bg2)
	end
	for _, s in ipairs(hooks.strokes) do
		if s and s.Parent then
			s.Color = C.Acc1
		end
	end
	for _, g in ipairs(hooks.grads) do
		if g and g.Parent then
			g.Color = ColorSequence.new(C.Acc1, C.Acc2)
		end
	end
	if hooks.activeTabBtn and hooks.activeTabBtn.Parent then
		hooks.activeTabBtn.BackgroundColor3 = C.Acc1
	end

	if displayName then
		notify("Тема обновлена", "Активен стиль: " .. tostring(displayName), 2.2)
	end
end

local function setGlassTransparency(percent)
	glassAlpha = math.clamp(tonumber(percent) or 22, 5, 65) / 100
	if hooks.mainBg then
		hooks.mainBg.BackgroundTransparency = glassAlpha
	end
end

task.spawn(function()
	animate(barFill, 0.7, {Size = UDim2.new(1, 0, 1, 0)})
	task.wait(0.75)
	if loadFrame and loadFrame.Parent then
		loadFrame:Destroy()
	end
	openWindow()
	notify("Добро пожаловать", "HUB // by qjy_25 готов к работе", 2.5)
end)

return {
	AddTab = addTab,
	Notify = notify,
	SetTheme = applyTheme,
	SetTransparency = setGlassTransparency
}
