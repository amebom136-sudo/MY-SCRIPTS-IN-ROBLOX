local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")

local SCRIPT_VERSION = 5.1
local SCRIPT_TITLE = "Cute Demon"
local LOGO_ASSET_ID = "rbxassetid://100154486958511"
local GLOBAL_KEY = "NeonBlockControllerState_v1"
local ACTION_LIFT_UP = "NeonBlock_MaxPriorityLiftUp"
local ACTION_LIFT_DOWN = "NeonBlock_MaxPriorityLiftDown"
local MAX_CAS_PRIORITY = 2147483647
local MOBILE_EDIT_DURATION = 15

local existingState = _G[GLOBAL_KEY]
if existingState then
	if existingState.Version == SCRIPT_VERSION then
		if existingState.ToggleGui then
			existingState.ToggleGui(true)
		end
		warn("[" .. SCRIPT_TITLE .. "] Already running latest version (v" .. tostring(SCRIPT_VERSION) .. ").")
		return
	elseif typeof(existingState.Cleanup) == "function" then
		warn("[" .. SCRIPT_TITLE .. "] Updating from v" .. tostring(existingState.Version) .. " to v" .. tostring(SCRIPT_VERSION) .. "...")
		existingState.Cleanup()
	end
end

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local config = {
	Length = 10,
	Width = 10,
	Thickness = 1.5,
	NeonStrength = 0.35,
	LiftSpeed = 16,
	Color = Color3.fromRGB(255, 45, 145),
	ManualHeightOffset = 0,
	FollowPlayer = true,
	FollowPlayerHeight = false,
	AutoLift = false,
	SpinBlock = false,
	PulseGlow = false,
	LockPosition = false,
	SnapToGrid = false,
	GhostMode = false,
	HasPointLight = true,
	RainbowCycle = false,
	BreatheSize = false,
	HighlightEdges = false,
	VisualHideOnly = false,
	EditMobileButtons = false,
	SwapSpawnDeleteTap = false,
	MaxPriorityKeyboardLock = false,
	Language = "AR" -- "AR" | "EN"
}

local LOCALE = {
	AR = {
		Title = "Cute Demon v5.1  |  X ترسيب • E/Q أو ↑/↓ طلوع وهبوط • Y واجهة",
		TabControls = "الأبعاد والألوان",
		TabFeatures = "الميزات والإجراءات",
		MaxLock = "أولوية قصوى للمربع (قفل E / Q)",
		VisualHide = "إخفاء الشكل فقط (البلوكة تبقى شغالة)",
		EditMobile = "تحريك أزرار الهاتف (15 ثانية)",
		EditMobileActive = "إيقاف تحريك الأزرار",
		SwapTap = "عكس زر الهاتف (نقرة حذف / مطولة ترسيب)",
		ResetMobile = "إعادة أماكن أزرار الهاتف الافتراضية",
		SpawnAction = "ترسيب البلوكة تحت اللاعب (Spawn)",
		FollowXZ = "تتبع حركة اللاعب (X / Z)",
		FollowY = "تتبع ارتفاع اللاعب عند القفز",
		AutoLift = "مصعد تلقائي للأعلى",
		Spin = "دوران مستمر للبلوكة",
		Pulse = "نبض توهج النيون",
		Breathe = "تمدد وتقلص ناعم للأبعاد",
		Edges = "تحديد حواف البلوكة (SelectionBox)",
		LockPos = "قفل مكان البلوكة الحالية",
		Snap = "محاذاة للشبكة الهندسية (Grid)",
		Ghost = "وضع الشبح (مرور بدون تصادم)",
		Light = "إضاءة محيطية (PointLight)",
		Rainbow = "تدرج ألوان نيون تلقائي",
		RandomColor = "اختيار لون نيون عشوائي فوراً",
		ResetY = "إعادة الارتفاع تحت القدمين (Reset Y)",
		TpAbove = "نقل اللاعب فوق البلوكة فوراً",
		CloneBlock = "تثبيت نسخة مستقلة من البلوكة",
		DeleteBlock = "حذف البلوكة الحالية",
		Length = "الطول",
		Width = "العرض",
		Thickness = "السمك",
		Neon = "قوة النيون / الشفافية",
		LiftSpeed = "سرعة الطلوع والهبوط",
		ColorPicker = "لوحة الألوان (اسحب الدوائر أو اضغط)",
		Extras = "الميزات والتحكم"
	},
	EN = {
		Title = "Cute Demon v5.1  |  X Spawn • E/Q or ↑/↓ Lift • Y GUI",
		TabControls = "Sliders & Color",
		TabFeatures = "Features & Actions",
		MaxLock = "Max Priority Lock (E / Q)",
		VisualHide = "Visual Hide Only (Keep Active)",
		EditMobile = "Move Mobile Buttons (15s)",
		EditMobileActive = "Stop Moving Buttons",
		SwapTap = "Swap Mobile Tap (Tap Del / Hold Spawn)",
		ResetMobile = "Reset Mobile Button Positions",
		SpawnAction = "Spawn Platform Under Player",
		FollowXZ = "Follow Player (X / Z)",
		FollowY = "Follow Player Height on Jump",
		AutoLift = "Auto Lift Upward",
		Spin = "Continuous Spin",
		Pulse = "Neon Glow Pulse",
		Breathe = "Smooth Size Breathe",
		Edges = "Highlight Edges (SelectionBox)",
		LockPos = "Lock Current Position",
		Snap = "Snap to Grid",
		Ghost = "Ghost Mode (No Collision)",
		Light = "Ambient Light (PointLight)",
		Rainbow = "Auto Neon Rainbow",
		RandomColor = "Pick Random Neon Color",
		ResetY = "Reset Height Under Feet (Reset Y)",
		TpAbove = "Teleport Player Above Platform",
		CloneBlock = "Clone Static Platform",
		DeleteBlock = "Delete Current Platform",
		Length = "Length",
		Width = "Width",
		Thickness = "Thickness",
		Neon = "Neon / Transparency",
		LiftSpeed = "Lift Speed",
		ColorPicker = "Color Picker (Drag Knobs or Click)",
		Extras = "Features & Controls"
	}
}

local function tr(key: string): string
	local dict = LOCALE[config.Language] or LOCALE.AR
	return dict[key] or LOCALE.AR[key] or key
end

local activeBlock: BasePart? = nil
local lockedY: number? = nil
local hue = 0.92
local sat = 0.82
local val = 1
local rainbowHue = 0
local mobileEditDeadline = 0
local isMaximized = true
local connections: {RBXScriptConnection} = {}

local function trackConn(conn: RBXScriptConnection)
	table.insert(connections, conn)
	return conn
end

local function getRootPart(): BasePart?
	local char = player.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function getFeetBaseY(root: BasePart): number
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hipHeight = hum and hum.HipHeight or 2
	local footBottomY = root.Position.Y - (root.Size.Y * 0.5) - hipHeight
	return footBottomY - (config.Thickness * 0.5) - 0.05
end

local function applyBlockProperties(part: BasePart)
	local scale = 1
	if config.BreatheSize then
		scale = 1 + math.sin(os.clock() * 3) * 0.12
	end

	part.Size = Vector3.new(config.Width * scale, config.Thickness, config.Length * scale)
	part.Material = Enum.Material.Neon
	part.Color = config.Color
	part.Anchored = true

	if config.VisualHideOnly then
		part.Transparency = 1
	else
		part.Transparency = math.clamp(config.NeonStrength, 0, 0.95)
	end
	part.CanCollide = not config.GhostMode

	local light = part:FindFirstChildOfClass("PointLight")
	if config.HasPointLight and not config.VisualHideOnly then
		if not light then
			light = Instance.new("PointLight")
			light.Parent = part
		end
		light.Color = config.Color
		light.Range = math.max(config.Width, config.Length) + 14
		light.Brightness = (1 - config.NeonStrength) * 4 + 1.2
	elseif light then
		light:Destroy()
	end

	local box = part:FindFirstChildOfClass("SelectionBox")
	if config.HighlightEdges and not config.VisualHideOnly then
		if not box then
			box = Instance.new("SelectionBox")
			box.Adornee = part
			box.LineThickness = 0.06
			box.Parent = part
		end
		box.Color3 = config.Color
	elseif box then
		box:Destroy()
	end
end

local function spawnBlockUnderPlayer()
	local root = getRootPart()
	if not root then return end

	if config.LockPosition and activeBlock then
		applyBlockProperties(activeBlock)
		return
	end

	config.ManualHeightOffset = 0

	if not activeBlock or not activeBlock.Parent then
		activeBlock = Instance.new("Part")
		activeBlock.Name = "NeonPlayerPlatform"
		activeBlock.TopSurface = Enum.SurfaceType.Smooth
		activeBlock.BottomSurface = Enum.SurfaceType.Smooth
		activeBlock.Parent = workspace
	end

	local targetY = getFeetBaseY(root)
	local targetPos = Vector3.new(root.Position.X, targetY, root.Position.Z)

	if config.SnapToGrid then
		targetPos = Vector3.new(
			math.round(targetPos.X / 4) * 4,
			targetPos.Y,
			math.round(targetPos.Z / 4) * 4
		)
	end

	lockedY = targetPos.Y
	activeBlock.CFrame = CFrame.new(targetPos)
	applyBlockProperties(activeBlock)
end

local function deleteCurrentBlock()
	if activeBlock then
		activeBlock:Destroy()
		activeBlock = nil
		lockedY = nil
	end
end

-- ==========================================
-- قفل الأولوية القصوى لأزرار الكيبورد (E / Q) للمربع
-- ==========================================
local kbUpHeld = false
local kbDownHeld = false
local updateKeyboardBadge: (() -> ())? = nil

local function handleLiftUpAction(_actionName: string, inputState: Enum.UserInputState, _inputObject: InputObject)
	if not UserInputService.KeyboardEnabled then
		return Enum.ContextActionResult.Pass
	end
	if UserInputService:GetFocusedTextBox() then
		kbUpHeld = false
		return Enum.ContextActionResult.Pass
	end
	if inputState == Enum.UserInputState.Begin then
		kbUpHeld = true
		return Enum.ContextActionResult.Sink
	elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
		kbUpHeld = false
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Sink
end

local function handleLiftDownAction(_actionName: string, inputState: Enum.UserInputState, _inputObject: InputObject)
	if not UserInputService.KeyboardEnabled then
		return Enum.ContextActionResult.Pass
	end
	if UserInputService:GetFocusedTextBox() then
		kbDownHeld = false
		return Enum.ContextActionResult.Pass
	end
	if inputState == Enum.UserInputState.Begin then
		kbDownHeld = true
		return Enum.ContextActionResult.Sink
	elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
		kbDownHeld = false
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Sink
end

local function syncKeyboardPriorityBinding()
	ContextActionService:UnbindAction(ACTION_LIFT_UP)
	ContextActionService:UnbindAction(ACTION_LIFT_DOWN)
	kbUpHeld = false
	kbDownHeld = false

	if config.MaxPriorityKeyboardLock and UserInputService.KeyboardEnabled then
		ContextActionService:BindActionAtPriority(
			ACTION_LIFT_UP,
			handleLiftUpAction,
			false,
			MAX_CAS_PRIORITY,
			Enum.KeyCode.E
		)
		ContextActionService:BindActionAtPriority(
			ACTION_LIFT_DOWN,
			handleLiftDownAction,
			false,
			MAX_CAS_PRIORITY,
			Enum.KeyCode.Q
		)
	end

	if updateKeyboardBadge then
		updateKeyboardBadge()
	end
end

-- ==========================================
-- واجهة جديدة بالكامل (180°) + دوائر مؤشر + لوجو Cute Demon
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CuteDemonControllerGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local logoButton = Instance.new("ImageButton")
logoButton.Name = "CuteDemonLogoButton"
logoButton.Size = UDim2.new(0, 66, 0, 66)
logoButton.Position = UDim2.new(1, -82, 0.5, -33)
logoButton.BackgroundColor3 = Color3.fromRGB(16, 10, 24)
logoButton.Image = LOGO_ASSET_ID
logoButton.ScaleType = Enum.ScaleType.Fit
logoButton.BorderSizePixel = 0
logoButton.AutoButtonColor = false
logoButton.Active = true
logoButton.ZIndex = 10
logoButton.Parent = screenGui
Instance.new("UICorner", logoButton).CornerRadius = UDim.new(1, 0)

local logoStroke = Instance.new("UIStroke")
logoStroke.Thickness = 2.6
logoStroke.Parent = logoButton

local logoGradient = Instance.new("UIGradient")
logoGradient.Rotation = 45
logoGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 45, 155)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(165, 45, 255)),
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 35, 65))
})
logoGradient.Parent = logoStroke

local FULL_W, FULL_H = 740, 540
local MINI_W, MINI_H = 480, 240

local mainFrame = Instance.new("Frame")
mainFrame.Name = "CuteDemonModernWindow"
mainFrame.Size = UDim2.new(0, FULL_W, 0, FULL_H)
mainFrame.Position = UDim2.new(0.5, -FULL_W * 0.5, 0.5, -FULL_H * 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 13, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.ZIndex = 5
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 18)

local mainGradient = Instance.new("UIGradient")
mainGradient.Rotation = 35
mainGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(14, 15, 24)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 15, 34)),
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(12, 13, 20))
})
mainGradient.Parent = mainFrame

local mainScale = Instance.new("UIScale")
mainScale.Scale = 1
mainScale.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = config.Color
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

-- شريط علوي عصري (أزرار ويندوز يسار + عنوان وتبديل لغة)
local topBar = Instance.new("Frame")
topBar.Name = "WindowTitleBar"
topBar.Size = UDim2.new(1, -24, 0, 44)
topBar.Position = UDim2.new(0, 12, 0, 12)
topBar.BackgroundColor3 = Color3.fromRGB(22, 24, 38)
topBar.BorderSizePixel = 0
topBar.ZIndex = 6
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

local topStroke = Instance.new("UIStroke")
topStroke.Color = Color3.fromRGB(70, 62, 108)
topStroke.Thickness = 1
topStroke.Parent = topBar

-- شريط تبويب حديث أسفل العنوان
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -24, 0, 36)
tabBar.Position = UDim2.new(0, 12, 0, 62)
tabBar.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
tabBar.BorderSizePixel = 0
tabBar.ZIndex = 6
tabBar.Parent = mainFrame
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 10)

local tab1Btn = Instance.new("TextButton")
tab1Btn.Size = UDim2.new(0.5, -6, 1, -6)
tab1Btn.Position = UDim2.new(0.5, 3, 0, 3)
tab1Btn.BackgroundColor3 = Color3.fromRGB(145, 38, 195)
tab1Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
tab1Btn.Font = Enum.Font.GothamBold
tab1Btn.TextSize = 12
tab1Btn.BorderSizePixel = 0
tab1Btn.ZIndex = 7
tab1Btn.Parent = tabBar
Instance.new("UICorner", tab1Btn).CornerRadius = UDim.new(0, 8)

local tab2Btn = Instance.new("TextButton")
tab2Btn.Size = UDim2.new(0.5, -6, 1, -6)
tab2Btn.Position = UDim2.new(0, 3, 0, 3)
tab2Btn.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
tab2Btn.TextColor3 = Color3.fromRGB(205, 210, 230)
tab2Btn.Font = Enum.Font.GothamBold
tab2Btn.TextSize = 12
tab2Btn.BorderSizePixel = 0
tab2Btn.ZIndex = 7
tab2Btn.Parent = tabBar
Instance.new("UICorner", tab2Btn).CornerRadius = UDim.new(0, 8)

local guiAnimTween: Tween? = nil
local guiToken = 0

local function setGuiVisible(state: boolean)
	guiToken += 1
	local currentToken = guiToken
	if guiAnimTween then
		guiAnimTween:Cancel()
		guiAnimTween = nil
	end

	if state then
		mainFrame.Visible = true
		mainScale.Scale = 0.82
		guiAnimTween = TweenService:Create(
			mainScale,
			TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Scale = 1 }
		)
		guiAnimTween:Play()
	else
		guiAnimTween = TweenService:Create(
			mainScale,
			TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Scale = 0.82 }
		)
		guiAnimTween:Play()
		guiAnimTween.Completed:Connect(function(playbackState)
			if playbackState == Enum.PlaybackState.Completed and guiToken == currentToken then
				mainFrame.Visible = false
				mainScale.Scale = 1
			end
		end)
	end
end

_G[GLOBAL_KEY] = {
	Version = SCRIPT_VERSION,
	Name = SCRIPT_TITLE,
	ToggleGui = setGuiVisible,
	Cleanup = function()
		ContextActionService:UnbindAction(ACTION_LIFT_UP)
		ContextActionService:UnbindAction(ACTION_LIFT_DOWN)
		for _, c in ipairs(connections) do
			c:Disconnect()
		end
		table.clear(connections)
		if activeBlock and activeBlock.Parent then
			activeBlock:Destroy()
		end
		if screenGui and screenGui.Parent then
			screenGui:Destroy()
		end
	end
}

-- سحب اللوجو
local draggingLogo = false
local movedWhileDrag = false
local dragStartPos = Vector2.zero
local logoStartPos = UDim2.new()

trackConn(logoButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingLogo = true
		movedWhileDrag = false
		dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
		logoStartPos = logoButton.Position
	end
end))

trackConn(UserInputService.InputChanged:Connect(function(input)
	if draggingLogo and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStartPos
		if delta.Magnitude > 6 then
			movedWhileDrag = true
		end
		logoButton.Position = UDim2.new(
			logoStartPos.X.Scale,
			logoStartPos.X.Offset + delta.X,
			logoStartPos.Y.Scale,
			logoStartPos.Y.Offset + delta.Y
		)
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if draggingLogo then
			draggingLogo = false
			if not movedWhileDrag then
				setGuiVisible(not mainFrame.Visible)
			end
		end
	end
end))

-- سحب النافذة على الكمبيوتر من شريط العنوان
local draggingWindow = false
local winDragStart = Vector2.zero
local winStartPos = UDim2.new()

trackConn(topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		draggingWindow = true
		winDragStart = Vector2.new(input.Position.X, input.Position.Y)
		winStartPos = mainFrame.Position
	end
end))

trackConn(UserInputService.InputChanged:Connect(function(input)
	if draggingWindow and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = Vector2.new(input.Position.X, input.Position.Y) - winDragStart
		mainFrame.Position = UDim2.new(
			winStartPos.X.Scale,
			winStartPos.X.Offset + delta.X,
			winStartPos.Y.Scale,
			winStartPos.Y.Offset + delta.Y
		)
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		draggingWindow = false
	end
end))

-- ==========================================
-- أزرار الهاتف (تحريك مفعّل فقط لمدة 15 ثانية أو حتى الإغلاق اليدوي)
-- ==========================================
local setMobileEditState: ((boolean) -> ())? = nil

local function makeMobileButtonDraggable(btn: GuiObject)
	local dragging = false
	local startMouse = Vector2.zero
	local startPos = UDim2.new()

	trackConn(btn.InputBegan:Connect(function(input)
		if not config.EditMobileButtons or os.clock() > mobileEditDeadline then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startMouse = Vector2.new(input.Position.X, input.Position.Y)
			startPos = btn.Position
		end
	end))

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startMouse
			btn.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

local defaultPositions = {
	Up = UDim2.new(0, 16, 0.55, -92),
	SpawnDel = UDim2.new(0, 16, 0.55, -28),
	Down = UDim2.new(0, 16, 0.55, 36)
}

local upHolding = false
local downHolding = false

local upBtn = Instance.new("TextButton")
upBtn.Name = "MobileUpBtn"
upBtn.Size = UDim2.new(0, 60, 0, 54)
upBtn.Position = defaultPositions.Up
upBtn.BackgroundColor3 = Color3.fromRGB(28, 18, 48)
upBtn.Text = "▲"
upBtn.TextColor3 = Color3.fromRGB(255, 85, 190)
upBtn.Font = Enum.Font.GothamBold
upBtn.TextSize = 24
upBtn.ZIndex = 9
upBtn.Parent = screenGui
Instance.new("UICorner", upBtn).CornerRadius = UDim.new(0, 12)
local upStroke = Instance.new("UIStroke")
upStroke.Color = Color3.fromRGB(255, 45, 155)
upStroke.Thickness = 1.6
upStroke.Parent = upBtn

local spawnDelBtn = Instance.new("TextButton")
spawnDelBtn.Name = "MobileSpawnDeleteBtn"
spawnDelBtn.Size = UDim2.new(0, 60, 0, 54)
spawnDelBtn.Position = defaultPositions.SpawnDel
spawnDelBtn.BackgroundColor3 = Color3.fromRGB(44, 15, 62)
spawnDelBtn.Text = "Spawn\n/ Del"
spawnDelBtn.TextColor3 = Color3.fromRGB(255, 105, 150)
spawnDelBtn.Font = Enum.Font.GothamBold
spawnDelBtn.TextSize = 11
spawnDelBtn.ZIndex = 9
spawnDelBtn.Parent = screenGui
Instance.new("UICorner", spawnDelBtn).CornerRadius = UDim.new(0, 12)
local spawnDelStroke = Instance.new("UIStroke")
spawnDelStroke.Color = Color3.fromRGB(255, 45, 155)
spawnDelStroke.Thickness = 1.6
spawnDelStroke.Parent = spawnDelBtn

local downBtn = Instance.new("TextButton")
downBtn.Name = "MobileDownBtn"
downBtn.Size = UDim2.new(0, 60, 0, 54)
downBtn.Position = defaultPositions.Down
downBtn.BackgroundColor3 = Color3.fromRGB(28, 18, 48)
downBtn.Text = "▼"
downBtn.TextColor3 = Color3.fromRGB(185, 95, 255)
downBtn.Font = Enum.Font.GothamBold
downBtn.TextSize = 24
downBtn.ZIndex = 9
downBtn.Parent = screenGui
Instance.new("UICorner", downBtn).CornerRadius = UDim.new(0, 12)
local downStroke = Instance.new("UIStroke")
downStroke.Color = Color3.fromRGB(155, 45, 255)
downStroke.Thickness = 1.6
downStroke.Parent = downBtn

local mobileButtons = {upBtn, spawnDelBtn, downBtn}
for _, b in ipairs(mobileButtons) do
	makeMobileButtonDraggable(b)
end

local function refreshMobileButtonBorders()
	local editColor = Color3.fromRGB(255, 220, 60)
	upStroke.Color = config.EditMobileButtons and editColor or Color3.fromRGB(255, 45, 155)
	spawnDelStroke.Color = config.EditMobileButtons and editColor or Color3.fromRGB(255, 45, 155)
	downStroke.Color = config.EditMobileButtons and editColor or Color3.fromRGB(155, 45, 255)
end

local pressStartClock = 0
local longPressTriggered = false
local LONG_PRESS_DURATION = 0.45

local function triggerPrimaryAction()
	if config.SwapSpawnDeleteTap then
		deleteCurrentBlock()
	else
		spawnBlockUnderPlayer()
	end
end

local function triggerSecondaryAction()
	if config.SwapSpawnDeleteTap then
		spawnBlockUnderPlayer()
	else
		deleteCurrentBlock()
	end
end

trackConn(spawnDelBtn.InputBegan:Connect(function(input)
	if config.EditMobileButtons then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pressStartClock = os.clock()
		longPressTriggered = false
	end
end))

trackConn(spawnDelBtn.InputEnded:Connect(function(input)
	if config.EditMobileButtons then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if not longPressTriggered and pressStartClock > 0 then
			triggerPrimaryAction()
		end
		pressStartClock = 0
		longPressTriggered = false
	end
end))

trackConn(upBtn.InputBegan:Connect(function(i)
	if not config.EditMobileButtons and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		upHolding = true
	end
end))
trackConn(upBtn.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		upHolding = false
	end
end))
trackConn(downBtn.InputBegan:Connect(function(i)
	if not config.EditMobileButtons and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		downHolding = true
	end
end))
trackConn(downBtn.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		downHolding = false
	end
end))

local function applyWindowSize(animate: boolean)
	local targetW = isMaximized and FULL_W or MINI_W
	local targetH = isMaximized and FULL_H or MINI_H
	local targetSize = UDim2.new(0, targetW, 0, targetH)
	if animate then
		TweenService:Create(
			mainFrame,
			TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Size = targetSize }
		):Play()
	else
		mainFrame.Size = targetSize
	end
end

local function applyResponsiveScaling()
	local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local isTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local baseW = isMaximized and FULL_W or MINI_W
	local baseH = isMaximized and FULL_H or MINI_H
	local maxW = vp.X * (vp.X < 650 and 0.92 or 0.85)
	local maxH = vp.Y * (vp.X < 650 and 0.85 or 0.82)
	local scaleFactor = math.clamp(math.min(maxW / baseW, maxH / baseH), 0.45, 1)

	mainScale.Scale = scaleFactor
	mainFrame.Position = UDim2.new(0.5, -(baseW * scaleFactor) * 0.5, 0.5, -(baseH * scaleFactor) * 0.5)

	local logoSize = (vp.X < 650) and 56 or 66
	logoButton.Size = UDim2.new(0, logoSize, 0, logoSize)

	local showMobilePad = isTouch or (vp.X < 900) or config.EditMobileButtons
	for _, b in ipairs(mobileButtons) do
		b.Visible = showMobilePad
	end

	syncKeyboardPriorityBinding()
end

applyWindowSize(false)
applyResponsiveScaling()
if camera then
	trackConn(camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveScaling))
end
trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	camera = workspace.CurrentCamera
	applyResponsiveScaling()
	if camera then
		trackConn(camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveScaling))
	end
end))

-- عناصر الشريط العلوي: أزرار الويندوز (— ، □ ، ✕) + زر اللغة AR/EN + شارة الكيبورد + العنوان
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -252, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = tr("Title")
titleLabel.TextColor3 = Color3.fromRGB(248, 240, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 11
titleLabel.TextXAlignment = Enum.TextXAlignment.Right
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.ZIndex = 7
titleLabel.Parent = topBar

local kbStatusBadge = Instance.new("TextLabel")
kbStatusBadge.Size = UDim2.new(0, 108, 0, 22)
kbStatusBadge.Position = UDim2.new(0, 152, 0.5, -11)
kbStatusBadge.BackgroundColor3 = Color3.fromRGB(95, 22, 62)
kbStatusBadge.Text = "MAX LOCK: E/Q"
kbStatusBadge.TextColor3 = Color3.fromRGB(255, 210, 235)
kbStatusBadge.Font = Enum.Font.GothamBold
kbStatusBadge.TextSize = 10
kbStatusBadge.Visible = false
kbStatusBadge.ZIndex = 7
kbStatusBadge.Parent = topBar
Instance.new("UICorner", kbStatusBadge).CornerRadius = UDim.new(0, 6)

updateKeyboardBadge = function()
	kbStatusBadge.Visible = UserInputService.KeyboardEnabled and config.MaxPriorityKeyboardLock
end

local langBtn = Instance.new("TextButton")
langBtn.Size = UDim2.new(0, 44, 0, 26)
langBtn.Position = UDim2.new(0, 102, 0.5, -13)
langBtn.BackgroundColor3 = Color3.fromRGB(65, 45, 115)
langBtn.Text = "EN"
langBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
langBtn.Font = Enum.Font.GothamBold
langBtn.TextSize = 11
langBtn.ZIndex = 7
langBtn.Parent = topBar
Instance.new("UICorner", langBtn).CornerRadius = UDim.new(0, 6)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(0, 70, 0.5, -13)
minBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 76)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
minBtn.ZIndex = 7
minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)
trackConn(minBtn.MouseButton1Click:Connect(function()
	setGuiVisible(false)
end))

local maxBtn = Instance.new("TextButton")
maxBtn.Size = UDim2.new(0, 26, 0, 26)
maxBtn.Position = UDim2.new(0, 39, 0.5, -13)
maxBtn.BackgroundColor3 = Color3.fromRGB(52, 56, 76)
maxBtn.Text = "□"
maxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
maxBtn.Font = Enum.Font.GothamBold
maxBtn.TextSize = 12
maxBtn.ZIndex = 7
maxBtn.Parent = topBar
Instance.new("UICorner", maxBtn).CornerRadius = UDim.new(0, 6)
trackConn(maxBtn.MouseButton1Click:Connect(function()
	isMaximized = not isMaximized
	maxBtn.Text = isMaximized and "□" or "❐"
	applyWindowSize(true)
	applyResponsiveScaling()
end))

local closeGuiBtn = Instance.new("TextButton")
closeGuiBtn.Size = UDim2.new(0, 26, 0, 26)
closeGuiBtn.Position = UDim2.new(0, 8, 0.5, -13)
closeGuiBtn.BackgroundColor3 = Color3.fromRGB(175, 35, 65)
closeGuiBtn.Text = "✕"
closeGuiBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeGuiBtn.Font = Enum.Font.GothamBold
closeGuiBtn.TextSize = 12
closeGuiBtn.ZIndex = 7
closeGuiBtn.Parent = topBar
Instance.new("UICorner", closeGuiBtn).CornerRadius = UDim.new(0, 6)
trackConn(closeGuiBtn.MouseButton1Click:Connect(function()
	setGuiVisible(false)
end))

-- لوحتا التبويب (يمكن عرضهما عبر التبويبات العلوية لتصميم أنظف وأكثر مرونة)
local controlsPage = Instance.new("ScrollingFrame")
controlsPage.Size = UDim2.new(1, -24, 1, -110)
controlsPage.Position = UDim2.new(0, 12, 0, 104)
controlsPage.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
controlsPage.BorderSizePixel = 0
controlsPage.ScrollBarThickness = 5
controlsPage.ScrollBarImageColor3 = Color3.fromRGB(255, 45, 155)
controlsPage.CanvasSize = UDim2.new(0, 0, 0, 565)
controlsPage.Visible = true
controlsPage.ZIndex = 6
controlsPage.Parent = mainFrame
Instance.new("UICorner", controlsPage).CornerRadius = UDim.new(0, 14)

local featuresPage = Instance.new("ScrollingFrame")
featuresPage.Size = UDim2.new(1, -24, 1, -110)
featuresPage.Position = UDim2.new(0, 12, 0, 104)
featuresPage.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
featuresPage.BorderSizePixel = 0
featuresPage.ScrollBarThickness = 5
featuresPage.ScrollBarImageColor3 = Color3.fromRGB(165, 45, 255)
featuresPage.CanvasSize = UDim2.new(0, 0, 0, 980)
featuresPage.Visible = false
featuresPage.ZIndex = 6
featuresPage.Parent = mainFrame
Instance.new("UICorner", featuresPage).CornerRadius = UDim.new(0, 14)

local function switchTab(showControls: boolean)
	controlsPage.Visible = showControls
	featuresPage.Visible = not showControls
	tab1Btn.BackgroundColor3 = showControls and Color3.fromRGB(145, 38, 195) or Color3.fromRGB(30, 33, 48)
	tab1Btn.TextColor3 = showControls and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 210, 230)
	tab2Btn.BackgroundColor3 = (not showControls) and Color3.fromRGB(145, 38, 195) or Color3.fromRGB(30, 33, 48)
	tab2Btn.TextColor3 = (not showControls) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 210, 230)
end

trackConn(tab1Btn.MouseButton1Click:Connect(function() switchTab(true) end))
trackConn(tab2Btn.MouseButton1Click:Connect(function() switchTab(false) end))

local refreshAllLabels: (() -> ())? = nil

trackConn(langBtn.MouseButton1Click:Connect(function()
	config.Language = (config.Language == "AR") and "EN" or "AR"
	langBtn.Text = (config.Language == "AR") and "EN" or "AR"
	titleLabel.Text = tr("Title")
	tab1Btn.Text = tr("TabControls")
	tab2Btn.Text = tr("TabFeatures")
	if refreshAllLabels then
		refreshAllLabels()
	end
end))

tab1Btn.Text = tr("TabControls")
tab2Btn.Text = tr("TabFeatures")

-- شريط تمرير حديث مع دائرة تحكم واضحة (Thumb Circle)
local function createSlider(parent: Instance, yPos: number, labelKey: string, minVal: number, maxVal: number, defaultVal: number, onChanged: (number) -> ())
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -20, 0, 54)
	card.Position = UDim2.new(0, 10, 0, yPos)
	card.BackgroundColor3 = Color3.fromRGB(25, 28, 44)
	card.BorderSizePixel = 0
	card.ZIndex = 7
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local currentValue = defaultVal

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(0.65, -12, 0, 20)
	nameLbl.Position = UDim2.new(0.35, 0, 0, 4)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = tr(labelKey)
	nameLbl.TextColor3 = Color3.fromRGB(238, 240, 252)
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.TextSize = 12
	nameLbl.TextXAlignment = Enum.TextXAlignment.Right
	nameLbl.ZIndex = 8
	nameLbl.Parent = card

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0.35, -12, 0, 20)
	valLbl.Position = UDim2.new(0, 12, 0, 4)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = string.format("%.2f", currentValue)
	valLbl.TextColor3 = Color3.fromRGB(255, 110, 195)
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextSize = 12
	valLbl.TextXAlignment = Enum.TextXAlignment.Left
	valLbl.ZIndex = 8
	valLbl.Parent = card

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -24, 0, 10)
	barBg.Position = UDim2.new(0, 12, 0, 32)
	barBg.BackgroundColor3 = Color3.fromRGB(45, 49, 72)
	barBg.BorderSizePixel = 0
	barBg.ZIndex = 8
	barBg.Parent = card
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

	local ratio = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 45, 145)
	fill.BorderSizePixel = 0
	fill.ZIndex = 9
	fill.Parent = barBg
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	-- دائرة المؤشر الجانبية (Thumb Knob)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 20, 0, 20)
	knob.Position = UDim2.new(ratio, -10, 0.5, -10)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.ZIndex = 10
	knob.Parent = barBg
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	local knobStroke = Instance.new("UIStroke")
	knobStroke.Color = Color3.fromRGB(255, 45, 145)
	knobStroke.Thickness = 2.5
	knobStroke.Parent = knob

	local dragging = false

	local function refreshText()
		nameLbl.Text = tr(labelKey)
		valLbl.Text = string.format("%.2f", currentValue)
	end

	local function updateFromInput(inputPosX: number)
		local alpha = math.clamp((inputPosX - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
		currentValue = minVal + (maxVal - minVal) * alpha
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, -10, 0.5, -10)
		refreshText()
		onChanged(currentValue)
	end

	trackConn(barBg.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromInput(input.Position.X)
		end
	end))

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position.X)
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	return refreshText
end

local sliderRefreshers: {() -> ()} = {}

table.insert(sliderRefreshers, createSlider(controlsPage, 10, "Length", 2, 80, config.Length, function(v)
	config.Length = v
	if activeBlock then applyBlockProperties(activeBlock) end
end))

table.insert(sliderRefreshers, createSlider(controlsPage, 70, "Width", 2, 80, config.Width, function(v)
	config.Width = v
	if activeBlock then applyBlockProperties(activeBlock) end
end))

table.insert(sliderRefreshers, createSlider(controlsPage, 130, "Thickness", 0.2, 20, config.Thickness, function(v)
	config.Thickness = v
	if activeBlock then applyBlockProperties(activeBlock) end
end))

table.insert(sliderRefreshers, createSlider(controlsPage, 190, "Neon", 0, 0.9, config.NeonStrength, function(v)
	config.NeonStrength = v
	if activeBlock then applyBlockProperties(activeBlock) end
end))

table.insert(sliderRefreshers, createSlider(controlsPage, 250, "LiftSpeed", 2, 80, config.LiftSpeed, function(v)
	config.LiftSpeed = v
end))

-- بطاقة لوحة الألوان مع دوائر مؤشر على الطيف والمربع
local colorCard = Instance.new("Frame")
colorCard.Size = UDim2.new(1, -20, 0, 235)
colorCard.Position = UDim2.new(0, 10, 0, 312)
colorCard.BackgroundColor3 = Color3.fromRGB(25, 28, 44)
colorCard.BorderSizePixel = 0
colorCard.ZIndex = 7
colorCard.Parent = controlsPage
Instance.new("UICorner", colorCard).CornerRadius = UDim.new(0, 12)

local colorHeader = Instance.new("TextLabel")
colorHeader.Size = UDim2.new(1, -66, 0, 26)
colorHeader.Position = UDim2.new(0, 54, 0, 8)
colorHeader.BackgroundTransparency = 1
colorHeader.Text = tr("ColorPicker")
colorHeader.TextColor3 = Color3.fromRGB(255, 255, 255)
colorHeader.Font = Enum.Font.GothamBold
colorHeader.TextSize = 12
colorHeader.TextXAlignment = Enum.TextXAlignment.Right
colorHeader.ZIndex = 8
colorHeader.Parent = colorCard

local colorPreview = Instance.new("Frame")
colorPreview.Size = UDim2.new(0, 38, 0, 24)
colorPreview.Position = UDim2.new(0, 12, 0, 9)
colorPreview.BackgroundColor3 = config.Color
colorPreview.BorderSizePixel = 0
colorPreview.ZIndex = 8
colorPreview.Parent = colorCard
Instance.new("UICorner", colorPreview).CornerRadius = UDim.new(0, 7)

local svBox = Instance.new("ImageLabel")
svBox.Size = UDim2.new(1, -24, 0, 148)
svBox.Position = UDim2.new(0, 12, 0, 42)
svBox.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
svBox.BorderSizePixel = 0
svBox.Image = "rbxassetid://4155801252"
svBox.ZIndex = 8
svBox.Parent = colorCard
Instance.new("UICorner", svBox).CornerRadius = UDim.new(0, 10)

-- دائرة مؤشر داخل مربع SV
local svKnob = Instance.new("Frame")
svKnob.Size = UDim2.new(0, 16, 0, 16)
svKnob.Position = UDim2.new(sat, -8, 1 - val, -8)
svKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
svKnob.BorderSizePixel = 0
svKnob.ZIndex = 10
svKnob.Parent = svBox
Instance.new("UICorner", svKnob).CornerRadius = UDim.new(1, 0)
local svKnobStroke = Instance.new("UIStroke")
svKnobStroke.Color = Color3.fromRGB(15, 15, 22)
svKnobStroke.Thickness = 2
svKnobStroke.Parent = svKnob

local hueBar = Instance.new("Frame")
hueBar.Size = UDim2.new(1, -24, 0, 16)
hueBar.Position = UDim2.new(0, 12, 0, 202)
hueBar.BorderSizePixel = 0
hueBar.ZIndex = 8
hueBar.Parent = colorCard
Instance.new("UICorner", hueBar).CornerRadius = UDim.new(1, 0)

local hueGradient = Instance.new("UIGradient")
hueGradient.Rotation = 0
hueGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0, 1, 1)),
	ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
	ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
	ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 1, 1)),
	ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
	ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
	ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1, 1, 1))
})
hueGradient.Parent = hueBar

-- دائرة مؤشر على شريط الألوان Hue
local hueKnob = Instance.new("Frame")
hueKnob.Size = UDim2.new(0, 20, 0, 20)
hueKnob.Position = UDim2.new(hue, -10, 0.5, -10)
hueKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
hueKnob.BorderSizePixel = 0
hueKnob.ZIndex = 10
hueKnob.Parent = hueBar
Instance.new("UICorner", hueKnob).CornerRadius = UDim.new(1, 0)
local hueKnobStroke = Instance.new("UIStroke")
hueKnobStroke.Color = Color3.fromHSV(hue, 1, 1)
hueKnobStroke.Thickness = 2.5
hueKnobStroke.Parent = hueKnob

local function syncColorKnobs()
	hueKnob.Position = UDim2.new(hue, -10, 0.5, -10)
	hueKnobStroke.Color = Color3.fromHSV(hue, 1, 1)
	svKnob.Position = UDim2.new(sat, -8, 1 - val, -8)
end

local function commitSelectedColor()
	config.RainbowCycle = false
	config.Color = Color3.fromHSV(hue, sat, val)
	colorPreview.BackgroundColor3 = config.Color
	mainStroke.Color = config.Color
	syncColorKnobs()
	if activeBlock then
		applyBlockProperties(activeBlock)
	end
end

local draggingHue = false
local draggingSV = false

local function sampleHue(mouseX: number)
	hue = math.clamp((mouseX - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
	svBox.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
	commitSelectedColor()
end

local function sampleSV(mouseX: number, mouseY: number)
	sat = math.clamp((mouseX - svBox.AbsolutePosition.X) / svBox.AbsoluteSize.X, 0, 1)
	val = 1 - math.clamp((mouseY - svBox.AbsolutePosition.Y) / svBox.AbsoluteSize.Y, 0, 1)
	commitSelectedColor()
end

trackConn(hueBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingHue = true
		sampleHue(input.Position.X)
	end
end))

trackConn(svBox.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSV = true
		sampleSV(input.Position.X, input.Position.Y)
	end
end))

trackConn(UserInputService.InputChanged:Connect(function(input)
	if not mainFrame.Visible then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if draggingHue then
			sampleHue(input.Position.X)
		elseif draggingSV then
			sampleSV(input.Position.X, input.Position.Y)
		end
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingHue = false
		draggingSV = false
	end
end))

-- صفحة الميزات والإجراءات
local extrasTitle = Instance.new("TextLabel")
extrasTitle.Size = UDim2.new(1, -24, 0, 28)
extrasTitle.Position = UDim2.new(0, 12, 0, 10)
extrasTitle.BackgroundTransparency = 1
extrasTitle.Text = tr("Extras")
extrasTitle.TextColor3 = Color3.fromRGB(255, 85, 190)
extrasTitle.Font = Enum.Font.GothamBold
extrasTitle.TextSize = 14
extrasTitle.TextXAlignment = Enum.TextXAlignment.Right
extrasTitle.ZIndex = 7
extrasTitle.Parent = featuresPage

local nextY = 44
local labelRefreshers: {() -> ()} = {}
local mobileTimerBtn: TextButton? = nil

local function addToggleFeature(labelKey: string, initial: boolean, callback: (boolean) -> ()): (TextButton, (boolean) -> ())
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 34)
	btn.Position = UDim2.new(0, 12, 0, nextY)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.ZIndex = 7
	btn.Parent = featuresPage
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1
	stroke.Parent = btn

	local state = initial
	local function refreshVisual()
		btn.BackgroundColor3 = state and Color3.fromRGB(145, 38, 195) or Color3.fromRGB(32, 36, 52)
		stroke.Color = state and Color3.fromRGB(255, 75, 185) or Color3.fromRGB(60, 65, 88)
		if labelKey == "EditMobile" and state then
			local rem = math.max(0, math.ceil(mobileEditDeadline - os.clock()))
			btn.Text = "✔ " .. tr("EditMobileActive") .. " (" .. tostring(rem) .. "s)"
		else
			btn.Text = (state and "✔ " or "✖ ") .. tr(labelKey)
		end
	end
	refreshVisual()
	table.insert(labelRefreshers, refreshVisual)

	local function applyState(newState: boolean)
		state = newState
		refreshVisual()
		callback(state)
	end

	trackConn(btn.MouseButton1Click:Connect(function()
		applyState(not state)
	end))

	nextY += 40
	return btn, applyState
end

local function addActionButton(labelKey: string, color: Color3, callback: () -> ())
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 34)
	btn.Position = UDim2.new(0, 12, 0, nextY)
	btn.BackgroundColor3 = color
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = tr(labelKey)
	btn.ZIndex = 7
	btn.Parent = featuresPage
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

	table.insert(labelRefreshers, function()
		btn.Text = tr(labelKey)
	end)

	trackConn(btn.MouseButton1Click:Connect(callback))
	nextY += 40
end

local applyMobileEditState: ((boolean) -> ())? = nil

if UserInputService.KeyboardEnabled then
	addToggleFeature("MaxLock", config.MaxPriorityKeyboardLock, function(s)
		config.MaxPriorityKeyboardLock = s
		syncKeyboardPriorityBinding()
	end)
end

addToggleFeature("VisualHide", config.VisualHideOnly, function(s)
	config.VisualHideOnly = s
	if activeBlock then applyBlockProperties(activeBlock) end
end)

local editBtnRef, editApplyFn = addToggleFeature("EditMobile", false, function(s)
	config.EditMobileButtons = s
	if s then
		mobileEditDeadline = os.clock() + MOBILE_EDIT_DURATION
		upHolding = false
		downHolding = false
		pressStartClock = 0
	else
		mobileEditDeadline = 0
	end
	refreshMobileButtonBorders()
	applyResponsiveScaling()
end)
mobileTimerBtn = editBtnRef
applyMobileEditState = editApplyFn

setMobileEditState = function(enabled: boolean)
	if applyMobileEditState then
		applyMobileEditState(enabled)
	end
end

addToggleFeature("SwapTap", config.SwapSpawnDeleteTap, function(s)
	config.SwapSpawnDeleteTap = s
end)
addActionButton("ResetMobile", Color3.fromRGB(90, 85, 130), function()
	upBtn.Position = defaultPositions.Up
	spawnDelBtn.Position = defaultPositions.SpawnDel
	downBtn.Position = defaultPositions.Down
end)
addActionButton("SpawnAction", Color3.fromRGB(220, 40, 120), function()
	spawnBlockUnderPlayer()
end)
addToggleFeature("FollowXZ", config.FollowPlayer, function(s) config.FollowPlayer = s end)
addToggleFeature("FollowY", config.FollowPlayerHeight, function(s) config.FollowPlayerHeight = s end)
addToggleFeature("AutoLift", config.AutoLift, function(s) config.AutoLift = s end)
addToggleFeature("Spin", config.SpinBlock, function(s) config.SpinBlock = s end)
addToggleFeature("Pulse", config.PulseGlow, function(s) config.PulseGlow = s end)
addToggleFeature("Breathe", config.BreatheSize, function(s)
	config.BreatheSize = s
	if activeBlock then applyBlockProperties(activeBlock) end
end)
addToggleFeature("Edges", config.HighlightEdges, function(s)
	config.HighlightEdges = s
	if activeBlock then applyBlockProperties(activeBlock) end
end)
addToggleFeature("LockPos", config.LockPosition, function(s)
	config.LockPosition = s
	if activeBlock then lockedY = activeBlock.Position.Y end
end)
addToggleFeature("Snap", config.SnapToGrid, function(s) config.SnapToGrid = s end)
addToggleFeature("Ghost", config.GhostMode, function(s)
	config.GhostMode = s
	if activeBlock then applyBlockProperties(activeBlock) end
end)
addToggleFeature("Light", config.HasPointLight, function(s)
	config.HasPointLight = s
	if activeBlock then applyBlockProperties(activeBlock) end
end)
addToggleFeature("Rainbow", config.RainbowCycle, function(s) config.RainbowCycle = s end)

addActionButton("RandomColor", Color3.fromRGB(200, 40, 120), function()
	config.RainbowCycle = false
	hue = math.random()
	sat = math.random(75, 100) / 100
	val = 1
	commitSelectedColor()
end)

addActionButton("ResetY", Color3.fromRGB(115, 55, 185), function()
	config.ManualHeightOffset = 0
	local root = getRootPart()
	if root and activeBlock then
		lockedY = getFeetBaseY(root)
	end
end)

addActionButton("TpAbove", Color3.fromRGB(35, 130, 95), function()
	local root = getRootPart()
	if root and activeBlock then
		root.CFrame = CFrame.new(activeBlock.Position + Vector3.new(0, activeBlock.Size.Y * 0.5 + 3.5, 0))
	end
end)

addActionButton("CloneBlock", Color3.fromRGB(95, 75, 165), function()
	if activeBlock then
		local clone = activeBlock:Clone()
		clone.Name = "NeonStaticClone"
		clone.Parent = workspace
	end
end)

addActionButton("DeleteBlock", Color3.fromRGB(165, 50, 60), function()
	deleteCurrentBlock()
end)

refreshAllLabels = function()
	colorHeader.Text = tr("ColorPicker")
	extrasTitle.Text = tr("Extras")
	for _, fn in ipairs(sliderRefreshers) do
		fn()
	end
	for _, fn in ipairs(labelRefreshers) do
		fn()
	end
end

trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.X then
		spawnBlockUnderPlayer()
	elseif input.KeyCode == Enum.KeyCode.Y then
		setGuiVisible(not mainFrame.Visible)
	end
end))

trackConn(RunService.RenderStepped:Connect(function(dt)
	if config.EditMobileButtons then
		local rem = mobileEditDeadline - os.clock()
		if rem <= 0 then
			if setMobileEditState then
				setMobileEditState(false)
			end
		elseif mobileTimerBtn then
			mobileTimerBtn.Text = "✔ " .. tr("EditMobileActive") .. " (" .. tostring(math.ceil(rem)) .. "s)"
		end
	end

	if not config.EditMobileButtons and pressStartClock > 0 and not longPressTriggered then
		if (os.clock() - pressStartClock) >= LONG_PRESS_DURATION then
			longPressTriggered = true
			triggerSecondaryAction()
		end
	end

	if not activeBlock or not activeBlock.Parent then return end

	if not UserInputService:GetFocusedTextBox() then
		local deltaLift = config.LiftSpeed * dt
		local arrowUp = UserInputService.KeyboardEnabled and UserInputService:IsKeyDown(Enum.KeyCode.Up)
		local arrowDown = UserInputService.KeyboardEnabled and UserInputService:IsKeyDown(Enum.KeyCode.Down)

		local liftUpActive = upHolding or arrowUp or (UserInputService.KeyboardEnabled and (kbUpHeld or (not config.MaxPriorityKeyboardLock and UserInputService:IsKeyDown(Enum.KeyCode.E))))
		local liftDownActive = downHolding or arrowDown or (UserInputService.KeyboardEnabled and (kbDownHeld or (not config.MaxPriorityKeyboardLock and UserInputService:IsKeyDown(Enum.KeyCode.Q))))

		if liftUpActive then
			config.ManualHeightOffset += deltaLift
		elseif liftDownActive then
			config.ManualHeightOffset -= deltaLift
		end
	end

	if config.RainbowCycle then
		rainbowHue = (rainbowHue + dt * 0.18) % 1
		config.Color = Color3.fromHSV(rainbowHue, 1, 1)
		activeBlock.Color = config.Color
		colorPreview.BackgroundColor3 = config.Color
		mainStroke.Color = config.Color
		hue = rainbowHue
		sat = 1
		val = 1
		svBox.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		syncColorKnobs()
		local light = activeBlock:FindFirstChildOfClass("PointLight")
		if light then light.Color = config.Color end
	end

	if config.PulseGlow and not config.VisualHideOnly then
		local wave = (math.sin(os.clock() * 4) + 1) * 0.5
		activeBlock.Transparency = math.clamp(config.NeonStrength * 0.5 + wave * 0.4, 0, 0.92)
	end

	if config.BreatheSize then
		applyBlockProperties(activeBlock)
	end

	if config.SpinBlock then
		activeBlock.CFrame = activeBlock.CFrame * CFrame.Angles(0, math.rad(45 * dt), 0)
	end

	if config.AutoLift then
		config.ManualHeightOffset += config.LiftSpeed * 0.5 * dt
	end

	if config.FollowPlayer and not config.LockPosition then
		local root = getRootPart()
		if root then
			local currentRot = activeBlock.CFrame - activeBlock.CFrame.Position
			local baseY = config.FollowPlayerHeight and getFeetBaseY(root) or (lockedY or getFeetBaseY(root))
			local targetPos = Vector3.new(
				root.Position.X,
				baseY + config.ManualHeightOffset,
				root.Position.Z
			)
			if config.SnapToGrid then
				targetPos = Vector3.new(
					math.round(targetPos.X / 4) * 4,
					targetPos.Y,
					math.round(targetPos.Z / 4) * 4
				)
			end
			activeBlock.CFrame = CFrame.new(targetPos) * currentRot
		end
	end
end))