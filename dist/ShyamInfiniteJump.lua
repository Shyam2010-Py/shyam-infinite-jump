--========================================================
-- SHYAM INFINITE JUMP V2.0.0
-- Developed by Shyam
-- Mobile UI | Themes | Settings | Jump Counter | Speed
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local DEBUG = false
local function log(...)
    if DEBUG then print("[Shyam]", ...) end
end

--========================================================
-- CLEANUP
--========================================================
if _G.ShyamV111Cleanup then
    pcall(_G.ShyamV111Cleanup)
end

local Connections = {}
local Destroyed = false

local function Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(Connections, connection)
    return connection
end

--========================================================
-- CONFIG
--========================================================
local Enabled = false
local JumpCount = 0
local LastJump = 0
local JumpDelay = 0.22
local Transparency = 0

local Themes = {
    Purple = Color3.fromRGB(125, 75, 220),
    Cyan   = Color3.fromRGB(0, 160, 210),
    Green  = Color3.fromRGB(35, 165, 105),
    Orange = Color3.fromRGB(225, 120, 35),
    Pink   = Color3.fromRGB(215, 75, 155)
}

local Theme = Themes.Purple

--========================================================
-- HELPERS
--========================================================
local function Create(class, properties, parent)
    local object = Instance.new(class)
    for key, value in pairs(properties) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function Round(object, radius)
    Create("UICorner", { CornerRadius = UDim.new(0, radius) }, object)
end

local function Animate(object, properties, duration, style, direction)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.25,
            style or Enum.EasingStyle.Quart,
            direction or Enum.EasingDirection.Out
        ),
        properties
    )
    tween:Play()
    return tween
end

--========================================================
-- GUI
--========================================================
local GUI = Create("ScreenGui", {
    Name = "ShyamV111",
    ResetOnSpawn = false,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

--========================================================
-- MAIN WINDOW
--========================================================
local Main = Create("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(300, 370),
    Position = UDim2.new(0.5, -150, 0.5, -185),
    BackgroundColor3 = Color3.fromRGB(25, 22, 43),
    BorderSizePixel = 0
}, GUI)
Round(Main, 16)

local Border = Create("UIStroke", { Color = Theme, Thickness = 2 }, Main)

--========================================================
-- HEADER
--========================================================
local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundTransparency = 1
}, Main)

local DragHandle = Create("Frame", {
    Size = UDim2.new(1, -125, 1, 0),
    BackgroundTransparency = 1,
    Active = true,
    ZIndex = 2
}, Header)

local Logo = Create("TextLabel", {
    Size = UDim2.fromOffset(42, 42),
    Position = UDim2.fromOffset(12, 10),
    BackgroundColor3 = Theme,
    Text = "S",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 25,
    Font = Enum.Font.GothamBold,
    ZIndex = 3
}, Header)
Round(Logo, 12)

local Title = Create("TextLabel", {
    Size = UDim2.fromOffset(130, 27),
    Position = UDim2.fromOffset(62, 8),
    BackgroundTransparency = 1,
    Text = "SHYAM",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3
}, Header)

local SubTitle = Create("TextLabel", {
    Size = UDim2.fromOffset(145, 18),
    Position = UDim2.fromOffset(62, 34),
    BackgroundTransparency = 1,
    Text = "INFINITE JUMP • V2.0.0",
    TextColor3 = Color3.fromRGB(175, 165, 195),
    TextSize = 9,
    Font = Enum.Font.Gotham,
    ZIndex = 3
}, Header)

local function HeaderButton(text, position, color)
    local button = Create("TextButton", {
        Size = UDim2.fromOffset(34, 34),
        Position = position,
        BackgroundColor3 = color,
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 21,
        Font = Enum.Font.GothamBold,
        ZIndex = 5
    }, Header)
    Round(button, 10)
    return button
end

local MinimizeButton = HeaderButton("−", UDim2.new(1, -120, 0, 12), Color3.fromRGB(65, 55, 85))
local SettingsButton = HeaderButton("⚙", UDim2.new(1, -80, 0, 12), Color3.fromRGB(65, 55, 85))
local CloseButton = HeaderButton("×", UDim2.new(1, -40, 0, 12), Color3.fromRGB(170, 55, 70))

--========================================================
-- JUMP TOGGLE
--========================================================
local JumpButton = Create("TextButton", {
    Size = UDim2.new(1, -24, 0, 48),
    Position = UDim2.fromOffset(12, 77),
    BackgroundColor3 = Color3.fromRGB(55, 48, 75),
    Text = "INFINITE JUMP : OFF",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, Main)
Round(JumpButton, 11)

--========================================================
-- COUNTER
--========================================================
local CounterPanel = Create("Frame", {
    Size = UDim2.new(1, -24, 0, 55),
    Position = UDim2.fromOffset(12, 135),
    BackgroundColor3 = Color3.fromRGB(42, 36, 63),
    BorderSizePixel = 0
}, Main)
Round(CounterPanel, 10)

Create("TextLabel", {
    Size = UDim2.new(0.6, 0, 0, 20),
    Position = UDim2.fromOffset(12, 5),
    BackgroundTransparency = 1,
    Text = "JUMP COUNTER",
    TextColor3 = Color3.fromRGB(180, 170, 205),
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, CounterPanel)

local CounterValue = Create("TextLabel", {
    Size = UDim2.new(0.6, 0, 0, 27),
    Position = UDim2.fromOffset(12, 23),
    BackgroundTransparency = 1,
    Text = "0",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 21,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, CounterPanel)

local ResetButton = Create("TextButton", {
    Size = UDim2.fromOffset(65, 30),
    Position = UDim2.new(1, -76, 0.5, -15),
    BackgroundColor3 = Theme,
    Text = "RESET",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 10,
    Font = Enum.Font.GothamBold
}, CounterPanel)
Round(ResetButton, 8)

--========================================================
-- FOOTER
--========================================================
Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 20),
    Position = UDim2.fromOffset(10, 340),
    BackgroundTransparency = 1,
    Text = "DEVELOPED BY SHYAM",
    TextColor3 = Color3.fromRGB(150, 140, 175),
    TextSize = 9,
    Font = Enum.Font.Gotham
}, Main)

--========================================================
-- SETTINGS WINDOW
--========================================================
local Settings = Create("Frame", {
    Name = "SettingsWindow",
    Size = UDim2.fromOffset(270, 220),
    Position = UDim2.new(0.5, -135, 0.5, -110),
    BackgroundColor3 = Color3.fromRGB(29, 25, 48),
    BorderSizePixel = 0,
    Visible = false
}, GUI)
Round(Settings, 15)

local SettingsBorder = Create("UIStroke", { Color = Theme, Thickness = 2 }, Settings)

Create("TextLabel", {
    Size = UDim2.new(1, -100, 0, 42),
    Position = UDim2.fromOffset(12, 5),
    BackgroundTransparency = 1,
    Text = "CUSTOM SETTINGS",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Settings)

local BackButton = Create("TextButton", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -80, 0, 9),
    BackgroundColor3 = Color3.fromRGB(65, 55, 85),
    Text = "←",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 19
}, Settings)
Round(BackButton, 9)

local SettingsMinimize = Create("TextButton", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -40, 0, 9),
    BackgroundColor3 = Color3.fromRGB(65, 55, 85),
    Text = "−",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 20
}, Settings)
Round(SettingsMinimize, 9)

--========================================================
-- THEME OPTIONS
--========================================================
Create("TextLabel", {
    Size = UDim2.new(1, -24, 0, 24),
    Position = UDim2.fromOffset(12, 50),
    BackgroundTransparency = 1,
    Text = "SELECT UI COLOR",
    TextColor3 = Color3.fromRGB(190, 180, 210),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Settings)

local ThemeNames = { "Purple", "Cyan", "Green", "Orange", "Pink" }
local ThemeButtons = {}

local function ApplyTheme(color, selectedName)
    Theme = color
    Border.Color = color
    SettingsBorder.Color = color
    Logo.BackgroundColor3 = color
    ResetButton.BackgroundColor3 = color
    if Enabled then
        JumpButton.BackgroundColor3 = color
    end
    for name, button in pairs(ThemeButtons) do
        button.Text = name == selectedName and "✓" or ""
    end
end

for i, name in ipairs(ThemeNames) do
    local button = Create("TextButton", {
        Size = UDim2.fromOffset(38, 38),
        Position = UDim2.fromOffset(12 + (i - 1) * 49, 83),
        BackgroundColor3 = Themes[name],
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 18,
        Font = Enum.Font.GothamBold
    }, Settings)
    Round(button, 10)
    ThemeButtons[name] = button
    Connect(button.Activated, function()
        ApplyTheme(Themes[name], name)
    end)
end

ApplyTheme(Theme, "Purple")

--========================================================
-- TRANSPARENCY CONTROL
--========================================================
local TransparencyButton = Create("TextButton", {
    Size = UDim2.new(1, -24, 0, 38),
    Position = UDim2.fromOffset(12, 137),
    BackgroundColor3 = Color3.fromRGB(55, 48, 75),
    Text = "PANEL TRANSPARENCY: 0%",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 11,
    Font = Enum.Font.GothamBold
}, Settings)
Round(TransparencyButton, 9)

Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 22),
    Position = UDim2.fromOffset(10, 183),
    BackgroundTransparency = 1,
    Text = "SHYAM PREMIUM INTERFACE",
    TextColor3 = Color3.fromRGB(155, 145, 180),
    TextSize = 9
}, Settings)

local TransparencyLevels = { 0, 0.15, 0.30, 0.45 }
local TransparencyIndex = 1

local function ApplyTransparency()
    Transparency = TransparencyLevels[TransparencyIndex]
    Main.BackgroundTransparency = Transparency
    Settings.BackgroundTransparency = Transparency
    TransparencyButton.Text = "PANEL TRANSPARENCY: "
        .. tostring(math.floor(Transparency * 100)) .. "%"
end

--========================================================
-- FLOATING BUTTON
--========================================================
local Floating = Create("TextButton", {
    Name = "FloatingButton",
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0.82, 0, 0.5, 0),
    BackgroundColor3 = Theme,
    Text = "S",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 25,
    Font = Enum.Font.GothamBold,
    Visible = false
}, GUI)
Round(Floating, 100)

--========================================================
-- SPEED SETTINGS
--========================================================
local DefaultWalkSpeed = 16
local SelectedSpeed = 16

local SpeedPanel = Create("Frame", {
    Name = "SpeedPanel",
    Size = UDim2.new(1, -24, 0, 138),
    Position = UDim2.fromOffset(12, 200),
    BackgroundColor3 = Color3.fromRGB(42, 36, 63),
    BorderSizePixel = 0
}, Main)
Round(SpeedPanel, 11)

Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 24),
    Position = UDim2.fromOffset(10, 5),
    BackgroundTransparency = 1,
    Text = "SPEED SETTINGS",
    TextColor3 = Color3.fromRGB(190, 180, 210),
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, SpeedPanel)

local MinusButton = Create("TextButton", {
    Size = UDim2.fromOffset(38, 38),
    Position = UDim2.fromOffset(10, 34),
    BackgroundColor3 = Theme,
    Text = "−",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 25,
    Font = Enum.Font.GothamBold
}, SpeedPanel)
Round(MinusButton, 9)

local SpeedInput = Create("TextBox", {
    Size = UDim2.new(1, -116, 0, 38),
    Position = UDim2.fromOffset(58, 34),
    BackgroundColor3 = Color3.fromRGB(28, 25, 44),
    Text = tostring(DefaultWalkSpeed),
    PlaceholderText = "Enter speed",
    TextColor3 = Color3.new(1, 1, 1),
    PlaceholderColor3 = Color3.fromRGB(150, 145, 170),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    ClearTextOnFocus = false,
    TextEditable = true
}, SpeedPanel)
Round(SpeedInput, 9)

local PlusButton = Create("TextButton", {
    Size = UDim2.fromOffset(38, 38),
    Position = UDim2.new(1, -48, 0, 34),
    BackgroundColor3 = Theme,
    Text = "+",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 23,
    Font = Enum.Font.GothamBold
}, SpeedPanel)
Round(PlusButton, 9)

local ApplySpeedButton = Create("TextButton", {
    Size = UDim2.new(0.5, -15, 0, 34),
    Position = UDim2.fromOffset(10, 82),
    BackgroundColor3 = Theme,
    Text = "APPLY",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, SpeedPanel)
Round(ApplySpeedButton, 9)

local ResetSpeedButton = Create("TextButton", {
    Size = UDim2.new(0.5, -15, 0, 34),
    Position = UDim2.new(0.5, 5, 0, 82),
    BackgroundColor3 = Color3.fromRGB(75, 65, 95),
    Text = "RESET",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, SpeedPanel)
Round(ResetSpeedButton, 9)

--========================================================
-- HUMANOID HELPERS
--========================================================
local function GetHumanoid()
    local character = Player.Character
    if not character then return nil end
    return character:FindFirstChildOfClass("Humanoid")
end

local function CaptureDefaultSpeed(character)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid or Destroyed then return end
    -- retry until the game settles the real default (up to 3s)
    local deadline = os.clock() + 3
    while os.clock() < deadline and not Destroyed and humanoid.Parent do
        task.wait(0.25)
        if humanoid.WalkSpeed > 0 and humanoid.WalkSpeed ~= DefaultWalkSpeed then
            DefaultWalkSpeed = humanoid.WalkSpeed
            SelectedSpeed = DefaultWalkSpeed
            SpeedInput.Text = tostring(DefaultWalkSpeed)
            return
        end
    end
end

if Player.Character then
    task.spawn(CaptureDefaultSpeed, Player.Character)
end
Connect(Player.CharacterAdded, function(character)
    task.spawn(CaptureDefaultSpeed, character)
end)

--========================================================
-- JUMP ENGINE (tap-only infinite jump)
--========================================================
local function DoJump()
    if Destroyed or not Enabled then return end
    local now = os.clock()
    if now - LastJump < JumpDelay then return end
    local humanoid = GetHumanoid()
    if not humanoid or humanoid.Health <= 0 then return end
    LastJump = now
    JumpCount += 1
    CounterValue.Text = tostring(JumpCount)
    humanoid.Jump = true
    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
end

-- JumpRequest fires once per press, not on hold. That is what makes this
-- tap-only: holding the button does not re-fire it, so no burst.
Connect(UIS.JumpRequest, DoJump)

--========================================================
-- UI WIRING
--========================================================
Connect(JumpButton.Activated, function()
    Enabled = not Enabled
    if Enabled then
        JumpButton.Text = "INFINITE JUMP : ON"
        JumpButton.BackgroundColor3 = Theme
    else
        JumpButton.Text = "INFINITE JUMP : OFF"
        JumpButton.BackgroundColor3 = Color3.fromRGB(55, 48, 75)
    end
end)

Connect(ResetButton.Activated, function()
    JumpCount = 0
    CounterValue.Text = "0"
end)

Connect(SettingsButton.Activated, function()
    Main.Visible = false
    Settings.Visible = true
end)

Connect(BackButton.Activated, function()
    Settings.Visible = false
    Main.Visible = true
end)

Connect(TransparencyButton.Activated, function()
    TransparencyIndex += 1
    if TransparencyIndex > #TransparencyLevels then
        TransparencyIndex = 1
    end
    ApplyTransparency()
end)

--========================================================
-- MINIMIZE / REOPEN
--========================================================
local function MinimizeMenu()
    Settings.Visible = false
    Main.Visible = false
    Floating.Visible = true
    Animate(Floating, { BackgroundColor3 = Theme }, 0.2)
end

local function ReopenMenu()
    Floating.Visible = false
    Settings.Visible = false
    Main.Visible = true
end

Connect(MinimizeButton.Activated, MinimizeMenu)
Connect(SettingsMinimize.Activated, MinimizeMenu)
Connect(Floating.Activated, ReopenMenu)

--========================================================
-- DRAG
--========================================================
local function MakeDraggable(object, handle)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPosition = nil

    Connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPosition = object.Position
        end
    end)

    Connect(UIS.InputChanged, function(input)
        if not dragging then return end
        local isMovement = input.UserInputType == Enum.UserInputType.MouseMovement
            or input == dragInput
        if not isMovement then return end
        local delta = input.Position - dragStart
        object.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end)

    Connect(UIS.InputEnded, function(input)
        if input == dragInput
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            dragInput = nil
        end
    end)
end

MakeDraggable(Main, DragHandle)

-- Settings drag: reuse the title bar
local SettingsDragHandle = Create("Frame", {
    Size = UDim2.new(1, -80, 0, 44),
    BackgroundTransparency = 1,
    Active = true,
    ZIndex = 2
}, Settings)
MakeDraggable(Settings, SettingsDragHandle)

-- Floating drag with tap detection
local floatingDragging = false
local floatingMoved = false
local floatingInput
local floatingStart
local floatingPosition

Connect(Floating.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        floatingDragging = true
        floatingMoved = false
        floatingInput = input
        floatingStart = input.Position
        floatingPosition = Floating.Position
    end
end)

Connect(UIS.InputChanged, function(input)
    if not floatingDragging then return end
    if input == floatingInput
    or input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - floatingStart
        if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
            floatingMoved = true
        end
        Floating.Position = UDim2.new(
            floatingPosition.X.Scale,
            floatingPosition.X.Offset + delta.X,
            floatingPosition.Y.Scale,
            floatingPosition.Y.Offset + delta.Y
        )
    end
end)

Connect(UIS.InputEnded, function(input)
    if input == floatingInput
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if floatingDragging and not floatingMoved then
            ReopenMenu()
        end
        floatingDragging = false
        floatingInput = nil
    end
end)

--========================================================
-- SPEED CONTROLS
--========================================================
local function UpdateSpeedInput(value)
    SelectedSpeed = value
    SpeedInput.Text = tostring(value)
end

Connect(MinusButton.Activated, function()
    local current = tonumber(SpeedInput.Text) or SelectedSpeed
    UpdateSpeedInput(math.max(1, current - 1))
end)

Connect(PlusButton.Activated, function()
    local current = tonumber(SpeedInput.Text) or SelectedSpeed
    UpdateSpeedInput(math.min(100, current + 1))
end)

Connect(ApplySpeedButton.Activated, function()
    local value = tonumber(SpeedInput.Text)
    if not value or value < 1 or value > 100 then
        SpeedInput.Text = tostring(SelectedSpeed)
        return
    end
    local humanoid = GetHumanoid()
    if not humanoid or humanoid.Health <= 0 then return end
    SelectedSpeed = value
    humanoid.WalkSpeed = value
end)

Connect(ResetSpeedButton.Activated, function()
    local humanoid = GetHumanoid()
    UpdateSpeedInput(DefaultWalkSpeed)
    if humanoid and humanoid.Health > 0 then
        humanoid.WalkSpeed = DefaultWalkSpeed
    end
end)

-- FocusLost clamp
Connect(SpeedInput.FocusLost, function()
    local value = tonumber(SpeedInput.Text)
    if not value or value < 1 or value > 100 then
        SpeedInput.Text = tostring(SelectedSpeed)
    else
        SelectedSpeed = value
    end
end)

--========================================================
-- SPLASH (cooler intro, same 5s hold)
--========================================================
Main.Visible = false
Settings.Visible = false
Floating.Visible = false

local Splash = Create("Frame", {
    Name = "ShyamSplash",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 100
}, GUI)

local SplashText = Create("TextLabel", {
    Name = "SplashText",
    Size = UDim2.new(1, -20, 0, 100),
    Position = UDim2.new(0, 10, 0.5, -50),
    BackgroundTransparency = 1,
    Text = "DEVELOPED BY SHYAM",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextTransparency = 1,
    TextSize = 42,
    TextScaled = true,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Center,
    ZIndex = 101
}, Splash)

local Accent = Create("Frame", {
    Size = UDim2.fromOffset(120, 4),
    Position = UDim2.new(0.5, -60, 0.5, 48),
    BackgroundColor3 = Color3.fromRGB(0, 180, 230),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 101
}, Splash)
Round(Accent, 5)

local Glow = Create("UIStroke", {
    Color = Color3.fromRGB(0, 180, 230),
    Thickness = 0,
    Transparency = 1
}, SplashText)

task.spawn(function()
    -- fade in with a slight scale pop for a premium feel
    SplashText.Size = UDim2.new(1, -20, 0, 90)
    local introTween = TweenService:Create(
        SplashText,
        TweenInfo.new(0.9, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        { TextTransparency = 0, Size = UDim2.new(1, -20, 0, 100) }
    )
    local accentTween = TweenService:Create(
        Accent,
        TweenInfo.new(0.9, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        { BackgroundTransparency = 0 }
    )
    local glowTween = TweenService:Create(
        Glow,
        TweenInfo.new(0.9, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        { Thickness = 2, Transparency = 0.4 }
    )
    introTween:Play()
    accentTween:Play()
    glowTween:Play()
    introTween.Completed:Wait()

    -- gentle breathing pulse while the brand is visible
    local pulse = 0
    local pulseConn = RunService.Heartbeat:Connect(function(dt)
        if Destroyed or not GUI.Parent then return end
        pulse += dt * 2
        local t = (math.sin(pulse) + 1) / 2
        Glow.Transparency = 0.55 - t * 0.25
        Accent.BackgroundColor3 = Color3.fromRGB(
            0,
            180 + math.floor(t * 40),
            230 + math.floor(t * 20)
        )
    end)
    table.insert(Connections, pulseConn)

    task.wait(5)

    if Destroyed or not GUI.Parent then return end

    local outroTween = TweenService:Create(
        SplashText,
        TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
        { TextTransparency = 1, Size = UDim2.new(1, -20, 0, 90) }
    )
    local accentOut = TweenService:Create(
        Accent,
        TweenInfo.new(0.7),
        { BackgroundTransparency = 1 }
    )
    local glowOut = TweenService:Create(
        Glow,
        TweenInfo.new(0.7),
        { Thickness = 0, Transparency = 1 }
    )
    outroTween:Play()
    accentOut:Play()
    glowOut:Play()
    outroTween.Completed:Wait()

    if Destroyed or not GUI.Parent then return end
    Splash:Destroy()

    Main.Visible = true
    Main.Size = UDim2.fromOffset(0, 0)
    TweenService:Create(
        Main,
        TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        { Size = UDim2.fromOffset(300, 370) }
    ):Play()

    log("intro complete")
end)

--========================================================
-- CLEANUP
--========================================================
local function Cleanup()
    if Destroyed then return end
    Destroyed = true
    Enabled = false

    -- restore captured jump/speed on teardown
    local humanoid = GetHumanoid()
    if humanoid and humanoid.Health > 0 then
        pcall(function() humanoid.WalkSpeed = DefaultWalkSpeed end)
    end

    for _, connection in ipairs(Connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(Connections)

    if GUI and GUI.Parent then
        GUI:Destroy()
    end

    if _G.ShyamV111Cleanup then
        _G.ShyamV111Cleanup = nil
    end
end

Connect(CloseButton.Activated, Cleanup)
_G.ShyamV111Cleanup = Cleanup

log("initialized")