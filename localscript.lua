local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")

local SCRIPT_VERSION = 5.2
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
		Title = "Cute Demon v5.2  |  X ترسيب • E/Q أو ↑/↓ طلوع وهبوط • Y واجهة",
		NavHome = "القائمة الرئيسية",
		NavColors = "الألوان",
		NavDimensions = "الأبعاد",
		NavFeatures = "الميزات والإجراءات",
		NavExit = "الخروج",
		HomeWelcome = "مرحباً بك في واجهة Cute Demon الأسطورية",
		HomeDesc = "اختر قسماً من القائمة على أقصى اليسار للتحكم بالأبعاد، الألوان، أو الميزات، أو اضغط الخروج لإزالة كل شيء.",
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
		Title = "Cute Demon v5.2  |  X Spawn • E/Q or ↑/↓ Lift • Y GUI",
		NavHome = "Main Menu",
		NavColors = "Colors",
		NavDimensions = "Dimensions",
		NavFeatures = "Features & Actions",
		NavExit = "Exit",
		HomeWelcome = "Welcome to Cute Demon Legendary Menu",
		HomeDesc = "Pick a section from the far-left sidebar to control dimensions, colors, or features, or press Exit to remove everything.",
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
local isCleanedUp = false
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
-- واجهة رئيسية أسطورية + قائمة أقصى اليسار + أشكال هندسية (بيت / فرشاة / مربع)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CuteDemonControllerGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local function cleanupEverything()
	if isCleanedUp then return end
	isCleanedUp = true

	ContextActionService:UnbindAction(ACTION_LIFT_UP)
	ContextActionService:UnbindAction(ACTION_LIFT_DOWN)

	for _, c in ipairs(connections) do
		c:Disconnect()
	end
	table.clear(connections)

	if activeBlock and activeBlock.Parent then
		activeBlock:Destroy()
		activeBlock = nil
	end

	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end

	if _G[GLOBAL_KEY] then
		_G[GLOBAL_KEY] = nil
	end
end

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

local FULL_W, FULL_H = 770, 540
local MINI_W, MINI_H = 520, 260

local mainFrame = Instance.new("Frame")
mainFrame.Name = "CuteDemonLegendaryWindow"
mainFrame.Size = UDim2.new(0, FULL_W, 0, FULL_H)
mainFrame.Position = UDim2.new(0.5, -FULL_W * 0.5, 0.5, -FULL_H * 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(11, 12, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.ZIndex = 5
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 18)

local mainGradient = Instance.new("UIGradient")
mainGradient.Rotation = 35
mainGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(14, 15, 26)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(24, 15, 38)),
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(11, 12, 20))
})
mainGradient.Parent = mainFrame

local mainScale = Instance.new("UIScale")
mainScale.Scale = 1
mainScale.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = config.Color
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Name = "WindowTitleBar"
topBar.Size = UDim2.new(1, -20, 0, 44)
topBar.Position = UDim2.new(0, 10, 0, 10)
topBar.BackgroundColor3 = Color3.fromRGB(20, 22, 36)
topBar.BorderSizePixel = 0
topBar.ZIndex = 6
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

local topStroke = Instance.new("UIStroke")
topStroke.Color = Color3.fromRGB(70, 62, 108)
topStroke.Thickness = 1
topStroke.Parent = topBar

-- قائمة أقصى اليسار (Sidebar) لجميع الأقسام والأزرار
local leftSidebar = Instance.new("ScrollingFrame")
leftSidebar.Name = "FarLeftSidebar"
leftSidebar.Size = UDim2.new(0, 198, 1, -66)
leftSidebar.Position = UDim2.new(0, 10, 0, 60)
leftSidebar.BackgroundColor3 = Color3.fromRGB(16, 18, 30)
leftSidebar.BorderSizePixel = 0
leftSidebar.ScrollBarThickness = 4
leftSidebar.ScrollBarImageColor3 = Color3.fromRGB(255, 45, 155)
leftSidebar.CanvasSize = UDim2.new(0, 0, 0, 460)
leftSidebar.ZIndex = 6
leftSidebar.Parent = mainFrame
Instance.new("UICorner", leftSidebar).CornerRadius = UDim.new(0, 14)
local sideStroke = Instance.new("UIStroke")
sideStroke.Color = Color3.fromRGB(55, 48, 86)
sideStroke.Thickness = 1
sideStroke.Parent = leftSidebar

-- منطقة المحتوى اليمنى
local contentArea = Instance.new("Frame")
contentArea.Name = "MainContentArea"
contentArea.Size = UDim2.new(1, -224, 1, -66)
contentArea.Position = UDim2.new(0, 214, 0, 60)
contentArea.BackgroundColor3 = Color3.fromRGB(17, 19, 31)
contentArea.BorderSizePixel = 0
contentArea.ZIndex = 6
contentArea.Parent = mainFrame
Instance.new("UICorner", contentArea).CornerRadius = UDim.new(0, 14)
local contentStroke = Instance.new("UIStroke")
contentStroke.Color = Color3.fromRGB(48, 44, 76)
contentStroke.Thickness = 1
contentStroke.Parent = contentArea

local guiAnimTween: Tween? = nil
local guiToken = 0

local function setGuiVisible(state: boolean)
	if isCleanedUp then return end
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
	Cleanup = cleanupEverything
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

-- شريط علوي: أزرار ويندوز (— ، □ ، ✕) + زر اللغة AR/EN + شارة الكيبورد + العنوان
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

-- الصفحات في منطقة المحتوى
local homePage = Instance.new("Frame")
homePage.Size = UDim2.new(1, -16, 1, -16)
homePage.Position = UDim2.new(0, 8, 0, 8)
homePage.BackgroundTransparency = 1
homePage.Visible = true
homePage.ZIndex = 7
homePage.Parent = contentArea

local dimensionsPage = Instance.new("ScrollingFrame")
dimensionsPage.Size = UDim2.new(1, -16, 1, -16)
dimensionsPage.Position = UDim2.new(0, 8, 0, 8)
dimensionsPage.BackgroundTransparency = 1
dimensionsPage.BorderSizePixel = 0
dimensionsPage.ScrollBarThickness = 5
dimensionsPage.ScrollBarImageColor3 = Color3.fromRGB(255, 45, 155)
dimensionsPage.CanvasSize = UDim2.new(0, 0, 0, 325)
dimensionsPage.Visible = false
dimensionsPage.ZIndex = 7
dimensionsPage.Parent = contentArea

local colorsPage = Instance.new("Frame")
colorsPage.Size = UDim2.new(1, -16, 1, -16)
colorsPage.Position = UDim2.new(0, 8, 0, 8)
colorsPage.BackgroundTransparency = 1
colorsPage.Visible = false
colorsPage.ZIndex = 7
colorsPage.Parent = contentArea

local featuresPage = Instance.new("ScrollingFrame")
featuresPage.Size = UDim2.new(1, -16, 1, -16)
featuresPage.Position = UDim2.new(0, 8, 0, 8)
featuresPage.BackgroundTransparency = 1
featuresPage.BorderSizePixel = 0
featuresPage.ScrollBarThickness = 5
featuresPage.ScrollBarImageColor3 = Color3.fromRGB(165, 45, 255)
featuresPage.CanvasSize = UDim2.new(0, 0, 0, 990)
featuresPage.Visible = false
featuresPage.ZIndex = 7
featuresPage.Parent = contentArea

-- محتوى صفحة القائمة الرئيسية
local homeBanner = Instance.new("Frame")
homeBanner.Size = UDim2.new(1, -8, 1, -8)
homeBanner.Position = UDim2.new(0, 4, 0, 4)
homeBanner.BackgroundColor3 = Color3.fromRGB(24, 27, 44)
homeBanner.BorderSizePixel = 0
homeBanner.ZIndex = 7
homeBanner.Parent = homePage
Instance.new("UICorner", homeBanner).CornerRadius = UDim.new(0, 14)

local homeTitle = Instance.new("TextLabel")
homeTitle.Size = UDim2.new(1, -32, 0, 36)
homeTitle.Position = UDim2.new(0, 16, 0.28, 0)
homeTitle.BackgroundTransparency = 1
homeTitle.Text = tr("HomeWelcome")
homeTitle.TextColor3 = Color3.fromRGB(255, 110, 195)
homeTitle.Font = Enum.Font.GothamBold
homeTitle.TextSize = 18
homeTitle.ZIndex = 8
homeTitle.Parent = homeBanner

local homeDesc = Instance.new("TextLabel")
homeDesc.Size = UDim2.new(1, -48, 0, 64)
homeDesc.Position = UDim2.new(0, 24, 0.44, 0)
homeDesc.BackgroundTransparency = 1
homeDesc.Text = tr("HomeDesc")
homeDesc.TextColor3 = Color3.fromRGB(220, 224, 242)
homeDesc.Font = Enum.Font.GothamMedium
homeDesc.TextSize = 13
homeDesc.TextWrapped = true
homeDesc.ZIndex = 8
homeDesc.Parent = homeBanner

-- دوال رسم الأشكال الهندسية للأيقونات (بيت / فرشاة ألوان / مربع)
local function buildHouseIcon(parent: Instance)
	local iconHolder = Instance.new("Frame")
	iconHolder.Size = UDim2.new(0, 22, 0, 22)
	iconHolder.Position = UDim2.new(1, -28, 0.5, -11)
	iconHolder.BackgroundTransparency = 1
	iconHolder.ZIndex = 8
	iconHolder.Parent = parent

	-- سقف البيت (شكل هندسي مائل)
	local roofL = Instance.new("Frame")
	roofL.Size = UDim2.new(0, 12, 0, 3)
	roofL.Position = UDim2.new(0.05, 0, 0.34, 0)
	roofL.Rotation = -38
	roofL.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	roofL.BorderSizePixel = 0
	roofL.ZIndex = 9
	roofL.Parent = iconHolder

	local roofR = Instance.new("Frame")
	roofR.Size = UDim2.new(0, 12, 0, 3)
	roofR.Position = UDim2.new(0.45, 0, 0.34, 0)
	roofR.Rotation = 38
	roofR.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	roofR.BorderSizePixel = 0
	roofR.ZIndex = 9
	roofR.Parent = iconHolder

	-- جسم البيت
	local body = Instance.new("Frame")
	body.Size = UDim2.new(0, 14, 0, 10)
	body.Position = UDim2.new(0.5, -7, 0.48, 0)
	body.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	body.BorderSizePixel = 0
	body.ZIndex = 8
	body.Parent = iconHolder
	Instance.new("UICorner", body).CornerRadius = UDim.new(0, 2)

	-- باب البيت
	local door = Instance.new("Frame")
	door.Size = UDim2.new(0, 4, 0, 6)
	door.Position = UDim2.new(0.5, -2, 1, -6)
	door.BackgroundColor3 = Color3.fromRGB(25, 20, 45)
	door.BorderSizePixel = 0
	door.ZIndex = 9
	door.Parent = body
end

local function buildBrushIcon(parent: Instance)
	local iconHolder = Instance.new("Frame")
	iconHolder.Size = UDim2.new(0, 22, 0, 22)
	iconHolder.Position = UDim2.new(1, -28, 0.5, -11)
	iconHolder.BackgroundTransparency = 1
	iconHolder.ZIndex = 8
	iconHolder.Parent = parent

	-- مقبض الفرشاة
	local handle = Instance.new("Frame")
	handle.Size = UDim2.new(0, 11, 0, 4)
	handle.Position = UDim2.new(0.08, 0, 0.62, 0)
	handle.Rotation = -35
	handle.BackgroundColor3 = Color3.fromRGB(255, 190, 95)
	handle.BorderSizePixel = 0
	handle.ZIndex = 8
	handle.Parent = iconHolder
	Instance.new("UICorner", handle).CornerRadius = UDim.new(1, 0)

	-- رأس الفرشاة (شعيرات الألوان)
	local tip = Instance.new("Frame")
	tip.Size = UDim2.new(0, 9, 0, 9)
	tip.Position = UDim2.new(0.52, 0, 0.14, 0)
	tip.Rotation = 15
	tip.BackgroundColor3 = Color3.fromRGB(255, 55, 165)
	tip.BorderSizePixel = 0
	tip.ZIndex = 9
	tip.Parent = iconHolder
	Instance.new("UICorner", tip).CornerRadius = UDim.new(0, 4)
end

local function buildSquareIcon(parent: Instance)
	local sq = Instance.new("Frame")
	sq.Size = UDim2.new(0, 14, 0, 14)
	sq.Position = UDim2.new(1, -24, 0.5, -7)
	sq.BackgroundTransparency = 1
	sq.BorderSizePixel = 0
	sq.ZIndex = 8
	sq.Parent = parent
	Instance.new("UICorner", sq).CornerRadius = UDim.new(0, 2)
	local sqStroke = Instance.new("UIStroke")
	sqStroke.Color = Color3.fromRGB(255, 255, 255)
	sqStroke.Thickness = 2.2
	sqStroke.Parent = sq
end

-- بناء أزرار القائمة في أقصى اليسار
local navButtons: { [string]: TextButton } = {}
local navY = 10

local function addSidebarNavButton(id: string, labelKey: string, iconBuilder: ((Frame) -> ())?, bgColor: Color3?, onClick: () -> ())
	local btn = Instance.new("TextButton")
	btn.Name = "Nav_" .. id
	btn.Size = UDim2.new(1, -16, 0, 38)
	btn.Position = UDim2.new(0, 8, 0, navY)
	btn.BackgroundColor3 = bgColor or Color3.fromRGB(30, 34, 52)
	btn.BorderSizePixel = 0
	btn.Text = tr(labelKey)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.ZIndex = 7
	btn.Parent = leftSidebar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = btn

	if iconBuilder then
		iconBuilder(btn)
	end

	navButtons[id] = btn
	navY += 44

	trackConn(btn.MouseButton1Click:Connect(onClick))
	return btn
end

local function selectPage(pageName: string)
	homePage.Visible = (pageName == "Home")
	dimensionsPage.Visible = (pageName == "Dimensions")
	colorsPage.Visible = (pageName == "Colors")
	featuresPage.Visible = (pageName == "Features")

	for id, btn in pairs(navButtons) do
		if id ~= "Exit" then
			local active = (id == pageName)
			btn.BackgroundColor3 = active and Color3.fromRGB(145, 38, 195) or Color3.fromRGB(30, 34, 52)
		end
	end
end

addSidebarNavButton("Home", "NavHome", buildHouseIcon, Color3.fromRGB(145, 38, 195), function()
	selectPage("Home")
end)

addSidebarNavButton("Colors", "NavColors", buildBrushIcon, nil, function()
	selectPage("Colors")
end)

addSidebarNavButton("Dimensions", "NavDimensions", buildSquareIcon, nil, function()
	selectPage("Dimensions")
end)

addSidebarNavButton("Features", "NavFeatures", nil, nil, function()
	selectPage("Features")
end)

-- زر الخروج باللون الأحمر في آخر القائمة لحذف كل شيء
addSidebarNavButton("Exit", "NavExit", nil, Color3.fromRGB(185, 32, 55), function()
	cleanupEverything()
end)

local refreshAllLabels: (() -> ())? = nil

trackConn(langBtn.MouseButton1Click:Connect(function()
	config.Language = (config.Language == "AR") and "EN" or "AR"
	langBtn.Text = (config.Language == "AR") and "EN" or "AR"
	titleLabel.Text = tr("Title")
	homeTitle.Text = tr("HomeWelcome")
	homeDesc.Text = tr("HomeDesc")
	for id, btn in pairs(navButtons) do
		if id == "Home" then btn.Text = tr("NavHome")
		elseif id == "Colors" then btn.Text = tr("NavColors")
		elseif id == "Dimensions" then btn.Text = tr("NavDimensions")
		elseif id == "Features" then btn.Text = tr("NavFeatures")
		elseif id == "Exit" then btn.Text = tr("NavExit")
		end
	end
	if refreshAllLabels then
		refreshAllLabels()
	end
end))

-- شريط تمرير حديث مع دائرة تحكم واضحة (Thumb Circle) داخل صفحة الأبعاد
local function createSlider(parent: Instance, yPos: number, labelKey: string, minVal: number, maxVal: number, defaultVal: number, onChanged: (number) -> ())
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -12, 0, 54)
	card.Position = UDim2.new(0, 6, 0, yPos)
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

table.insert(sliderRefreshers, createSlider(dimensionsPage, 8, "Length", 2, 80, config.Length, function(v)
	config.Length = v
	if activeBlock then applyBlockProperties(activeBlock) end
end))

table.insert(sliderRefreshers, createSlider(dimensionsPage, 68, "Width", 2, 80, config.Width, function(v)
	config.Width = v
	if activeBlock then applyBlockProperties(activeBlock) end
end))

table.insert(sliderRefreshers, createSlider(dimensionsPage, 128, "Thickness", 0.2, 20, config.Thickness, function(v)
	config.Thickness = v
	if activeBlock then applyBlockProperties(activeBlock) end
end))

table.insert(sliderRefreshers, createSlider(dimensionsPage, 188, "Neon", 0, 0.9, config.NeonStrength, function(v)
	config.NeonStrength = v
	if activeBlock then applyBlockProperties(activeBlock) end
end))

table.insert(sliderRefreshers, createSlider(dimensionsPage, 248, "LiftSpeed", 2, 80, config.LiftSpeed, function(v)
	config.LiftSpeed = v
end))

-- بطاقة لوحة الألوان مع دوائر مؤشر على الطيف والمربع
local colorCard = Instance.new("Frame")
colorCard.Size = UDim2.new(1, -12, 1, -12)
colorCard.Position = UDim2.new(0, 6, 0, 6)
colorCard.BackgroundColor3 = Color3.fromRGB(25, 28, 44)
colorCard.BorderSizePixel = 0
colorCard.ZIndex = 7
colorCard.Parent = colorsPage
Instance.new("UICorner", colorCard).CornerRadius = UDim.new(0, 12)

local colorHeader = Instance.new("TextLabel")
colorHeader.Size = UDim2.new(1, -66, 0, 26)
colorHeader.Position = UDim2.new(0, 54, 0, 10)
colorHeader.BackgroundTransparency = 1
colorHeader.Text = tr("ColorPicker")
colorHeader.TextColor3 = Color3.fromRGB(255, 255, 255)
colorHeader.Font = Enum.Font.GothamBold
colorHeader.TextSize = 12
colorHeader.TextXAlignment = Enum.TextXAlignment.Right
colorHeader.ZIndex = 8
colorHeader.Parent = colorCard

local colorPreview = Instance.new("Frame")
colorPreview.Size = UDim2.new(0, 42, 0, 24)
colorPreview.Position = UDim2.new(0, 12, 0, 11)
colorPreview.BackgroundColor3 = config.Color
colorPreview.BorderSizePixel = 0
colorPreview.ZIndex = 8
colorPreview.Parent = colorCard
Instance.new("UICorner", colorPreview).CornerRadius = UDim.new(0, 7)

local svBox = Instance.new("ImageLabel")
svBox.Size = UDim2.new(1, -24, 1, -96)
svBox.Position = UDim2.new(0, 12, 0, 44)
svBox.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
svBox.BorderSizePixel = 0
svBox.Image = "rbxassetid://4155801252"
svBox.ZIndex = 8
svBox.Parent = colorCard
Instance.new("UICorner", svBox).CornerRadius = UDim.new(0, 10)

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
hueBar.Position = UDim2.new(0, 12, 1, -34)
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
extrasTitle.Size = UDim2.new(1, -16, 0, 28)
extrasTitle.Position = UDim2.new(0, 8, 0, 6)
extrasTitle.BackgroundTransparency = 1
extrasTitle.Text = tr("Extras")
extrasTitle.TextColor3 = Color3.fromRGB(255, 85, 190)
extrasTitle.Font = Enum.Font.GothamBold
extrasTitle.TextSize = 14
extrasTitle.TextXAlignment = Enum.TextXAlignment.Right
extrasTitle.ZIndex = 7
extrasTitle.Parent = featuresPage

local nextY = 40
local labelRefreshers: {() -> ()} = {}
local mobileTimerBtn: TextButton? = nil

local function addToggleFeature(labelKey: string, initial: boolean, callback: (boolean) -> ()): (TextButton, (boolean) -> ())
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -16, 0, 34)
	btn.Position = UDim2.new(0, 8, 0, nextY)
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
	btn.Size = UDim2.new(1, -16, 0, 34)
	btn.Position = UDim2.new(0, 8, 0, nextY)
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
	if isCleanedUp then return end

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
