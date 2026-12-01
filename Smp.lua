--==================================================
-- MILLER PANEL V2 | CONTROL CENTER
-- Developer: Miller
-- Status: Script Under Testing
--==================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local mouse = player:GetMouse()

--==================================================
-- CLEANUP
--==================================================

local oldGui = playerGui:FindFirstChild("ControlPanelGui")
if oldGui then oldGui:Destroy() end

--==================================================
-- COLORS
--==================================================

local COLORS = {
    Background = Color3.fromRGB(11, 14, 23),
    Panel = Color3.fromRGB(19, 23, 35),
    Sidebar = Color3.fromRGB(15, 19, 30),
    Card = Color3.fromRGB(27, 33, 49),
    Input = Color3.fromRGB(22, 28, 42),

    Accent = Color3.fromRGB(126, 100, 255),
    Blue = Color3.fromRGB(65, 145, 255),
    Green = Color3.fromRGB(43, 205, 145),
    Red = Color3.fromRGB(240, 80, 105),
    Purple = Color3.fromRGB(170, 115, 255),

    Text = Color3.fromRGB(242, 245, 255),
    Muted = Color3.fromRGB(145, 157, 180),
    Border = Color3.fromRGB(48, 57, 79),
}

--==================================================
-- HELPERS
--==================================================

local function new(className, props, parent)
    local obj = Instance.new(className)

    for key, value in pairs(props or {}) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    new("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, obj)
end

local function outline(obj, color, transparency)
    new("UIStroke", {
        Color = color or COLORS.Border,
        Transparency = transparency or 0,
        Thickness = 1
    }, obj)
end

local function label(parent, text, size, position, fontSize, color)
    return new("TextLabel", {
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or COLORS.Text,
        TextSize = fontSize or 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

local function makeButton(parent, text, size, position, color)
    local btn = new("TextButton", {
        Size = size,
        Position = position,
        BackgroundColor3 = color or COLORS.Card,
        Text = text,
        TextColor3 = COLORS.Text,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = true,
        BorderSizePixel = 0,
    }, parent)

    round(btn, 9)
    return btn
end

--==================================================
-- MAIN GUI
--==================================================

local gui = new("ScreenGui", {
    Name = "ControlPanelGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

--==================================================
-- WINDOW
--==================================================

local window = new("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(490, 410),
    Position = UDim2.new(0.5, -245, 0.5, -205),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)

round(window, 15)
outline(window, COLORS.Border)

local windowScale = new("UIScale", {
    Scale = 0.9,
}, window)

local camera

local function updateScale()
    camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize

    windowScale.Scale = math.clamp(
        math.min(
            0.9,
            (viewport.X - 20) / 490,
            (viewport.Y - 20) / 410
        ),
        0.45,
        0.9
    )
end

updateScale()

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal(
        "ViewportSize"
    ):Connect(updateScale)
end

--==================================================
-- TOP BAR
--==================================================

local topbar = new("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, window)

new("Frame", {
    Size = UDim2.new(1, 0, 0, 2),
    Position = UDim2.new(0, 0, 1, -2),
    BackgroundColor3 = COLORS.Accent,
    BorderSizePixel = 0,
}, topbar)

label(topbar, "◆", UDim2.fromOffset(24, 30), UDim2.fromOffset(14, 8), 17, COLORS.Accent)
label(topbar, "MILLER PANEL", UDim2.fromOffset(180, 25), UDim2.fromOffset(43, 7), 14, COLORS.Text)
label(topbar, "CONTROL CENTER  /  V2", UDim2.fromOffset(180, 18), UDim2.fromOffset(43, 27), 8, COLORS.Muted)
label(topbar, "DEVELOPED BY MILLER", UDim2.fromOffset(145, 24), UDim2.new(1, -155, 0, 12), 8, COLORS.Muted)

--==================================================
-- WINDOW DRAGGING
--==================================================

local draggingWindow = false
local windowDragInput
local windowDragStart
local windowStartPosition

topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        draggingWindow = true
        windowDragInput = input
        windowDragStart = input.Position
        windowStartPosition = window.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not draggingWindow then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input == windowDragInput then

        local delta = input.Position - windowDragStart
        local scale = windowScale.Scale

        window.Position = UDim2.new(
            windowStartPosition.X.Scale,
            windowStartPosition.X.Offset + delta.X / scale,
            windowStartPosition.Y.Scale,
            windowStartPosition.Y.Offset + delta.Y / scale
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        draggingWindow = false
        windowDragInput = nil
    end
end)

--==================================================
-- SIDEBAR
--==================================================

local sidebar = new("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(0, 48),
    Size = UDim2.new(0, 142, 1, -48),
    BackgroundColor3 = COLORS.Sidebar,
    BorderSizePixel = 0,
}, window)

label(sidebar, "WORKSPACE", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(12, 12), 9, COLORS.Muted)

local homeTab = makeButton(sidebar, "⌂   الرئيسية", UDim2.new(1, -16, 0, 36), UDim2.fromOffset(8, 42), COLORS.Accent)
local playerTab = makeButton(sidebar, "◉   صفحة اللاعب", UDim2.new(1, -16, 0, 36), UDim2.fromOffset(8, 84), COLORS.Card)
local antiTab = makeButton(sidebar, "◈   المضادات", UDim2.new(1, -16, 0, 36), UDim2.fromOffset(8, 126), COLORS.Card)

new("Frame", {
    Size = UDim2.new(1, -20, 0, 1),
    Position = UDim2.fromOffset(10, 177),
    BackgroundColor3 = COLORS.Border,
    BorderSizePixel = 0,
}, sidebar)

label(sidebar, "DEVELOPER", UDim2.new(1, -20, 0, 20), UDim2.fromOffset(12, 190), 9, COLORS.Muted)

local statusDot = new("Frame", {
    Size = UDim2.fromOffset(7, 7),
    Position = UDim2.fromOffset(13, 224),
    BackgroundColor3 = COLORS.Green,
    BorderSizePixel = 0,
}, sidebar)

round(statusDot, 5)

label(sidebar, "المطور ميلر", UDim2.new(1, -30, 0, 22), UDim2.fromOffset(25, 216), 10, COLORS.Text)
label(sidebar, "سكربت تحت الاختبار", UDim2.new(1, -18, 0, 30), UDim2.fromOffset(11, 245), 9, COLORS.Accent)

--==================================================
-- CONTENT
--==================================================

local content = new("Frame", {
    Name = "PageContainer",
    Position = UDim2.fromOffset(142, 48),
    Size = UDim2.new(1, -142, 1, -48),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, window)

local function createPage(name)
    return new("Frame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, content)
end

local homePage = createPage("HomePage")
local playerPage = createPage("PlayerPage")
local antiPage = createPage("AntiPage")

local function switchPage(pageName)
    homePage.Visible = pageName == "Home"
    playerPage.Visible = pageName == "Player"
    antiPage.Visible = pageName == "Anti"

    homeTab.BackgroundColor3 = pageName == "Home" and COLORS.Accent or COLORS.Card
    playerTab.BackgroundColor3 = pageName == "Player" and COLORS.Accent or COLORS.Card
    antiTab.BackgroundColor3 = pageName == "Anti" and COLORS.Accent or COLORS.Card
end

homeTab.Activated:Connect(function()
    switchPage("Home")
end)

playerTab.Activated:Connect(function()
    switchPage("Player")
end)

antiTab.Activated:Connect(function()
    switchPage("Anti")
end)

--==================================================
-- TELEPORT COORDINATES
--==================================================

local posInsidePrison = CFrame.new(2103.50, 4.77, -151.28)

local spawnPos = Vector3.new(
    2042.36865234375,
    2.7812340259552,
    1884.031494140625
)

local posOriginalSpawn = CFrame.new(spawnPos.X, spawnPos.Y, spawnPos.Z)

local targetCoord = CFrame.new(34918.96, 19915.68, 4876.06)

--==================================================
-- TELEPORT
--==================================================

local function teleportAndLock(cf)
    local character = player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid then return end

    humanoid.PlatformStand = true

    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    for _ = 1, 5 do
        root.CFrame = cf
        task.wait(0.01)
    end

    humanoid.PlatformStand = false
end

local isMaldivesActive = false

local function triggerMaldives(duration, btn)
    if isMaldivesActive then return end

    local character = player.Character or player.CharacterAdded:Wait()
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    isMaldivesActive = true
    local savedCFrame = root.CFrame

    if btn then
        btn.Text = "في المالديف..."
    end

    pcall(function()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.new(9999999999, 999999, root.Position.Z)
    end)

    task.delay(duration or 3, function()
        local currentChar = player.Character
        local currentRoot = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
        if currentRoot and savedCFrame then
            pcall(function()
                currentRoot.AssemblyLinearVelocity = Vector3.zero
                currentRoot.AssemblyAngularVelocity = Vector3.zero
                currentRoot.CFrame = savedCFrame
            end)
        end

        isMaldivesActive = false
        if btn then
            btn.Text = "المالديف"
        end
    end)
end

--==================================================
-- ACTION CARDS
--==================================================

label(homePage, "الصفحة الرئيسية", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 12), 18, COLORS.Text)
label(homePage, "اختَر العملية التي تريد تنفيذها", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 42), 10, COLORS.Muted)

local function makeActionCard(y, title, description, buttonText, accent)
    local card = new("Frame", {
        Size = UDim2.new(1, -24, 0, 68),
        Position = UDim2.fromOffset(12, y),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, homePage)

    round(card, 11)
    outline(card, COLORS.Border)

    new("Frame", {
        Size = UDim2.fromOffset(3, 42),
        Position = UDim2.fromOffset(0, 13),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
    }, card)

    label(card, title, UDim2.new(1, -115, 0, 23), UDim2.fromOffset(12, 8), 12, COLORS.Text)
    label(card, description, UDim2.new(1, -115, 0, 20), UDim2.fromOffset(12, 34), 9, COLORS.Muted)

    
