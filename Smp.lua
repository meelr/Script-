
--==================================================
-- MILLER PANEL V4 | ELITE CONTROL CENTER
-- Developer: Miller
--==================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local mouse = player:GetMouse()

--==================================================
-- SETTINGS
--==================================================

local SETTINGS = {
    IconImage = "rbxassetid://0", -- ضع ID صورة الشبح هنا
    VoidDuration = 3,
}

--==================================================
-- CLEANUP
--==================================================

local oldGui = playerGui:FindFirstChild("ControlPanelGui")
if oldGui then
    oldGui:Destroy()
end

--==================================================
-- COLORS
--==================================================

local C = {
    Background = Color3.fromRGB(9, 10, 17),
    Panel = Color3.fromRGB(15, 17, 28),
    Sidebar = Color3.fromRGB(12, 14, 23),
    Card = Color3.fromRGB(21, 24, 38),
    CardHover = Color3.fromRGB(29, 32, 49),
    Input = Color3.fromRGB(17, 20, 32),

    Accent = Color3.fromRGB(145, 95, 255),
    AccentDark = Color3.fromRGB(91, 55, 180),
    Blue = Color3.fromRGB(75, 145, 255),
    Green = Color3.fromRGB(48, 210, 150),
    Red = Color3.fromRGB(245, 78, 105),
    Purple = Color3.fromRGB(180, 110, 255),

    Text = Color3.fromRGB(245, 245, 255),
    Muted = Color3.fromRGB(132, 140, 163),
    Border = Color3.fromRGB(43, 46, 66),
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

local function stroke(obj, color, transparency, thickness)
    new("UIStroke", {
        Color = color or C.Border,
        Transparency = transparency or 0,
        Thickness = thickness or 1
    }, obj)
end

local function gradient(obj, color1, color2, rotation)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, color1),
            ColorSequenceKeypoint.new(1, color2)
        }),
        Rotation = rotation or 0
    }, obj)
end

local function tween(obj, properties, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(
            duration or 0.2,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        properties
    ):Play()
end

local function makeLabel(parent, text, size, position, fontSize, color, font)
    return new("TextLabel", {
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or C.Text,
        TextSize = fontSize or 12,
        Font = font or Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

local function makeButton(parent, text, size, position, color, textSize)
    local btn = new("TextButton", {
        Size = size,
        Position = position,
        BackgroundColor3 = color or C.Card,
        Text = text,
        TextColor3 = C.Text,
        TextSize = textSize or 11,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, parent)

    round(btn, 10)

    btn.MouseEnter:Connect(function()
        tween(btn, {
            BackgroundColor3 = C.CardHover
        }, 0.15)
    end)

    btn.MouseLeave:Connect(function()
        if btn:GetAttribute("KeepColor") then return end
        tween(btn, {
            BackgroundColor3 = color or C.Card
        }, 0.15)
    end)

    return btn
end

local function makeCard(parent, size, position)
    local card = new("Frame", {
        Size = size,
        Position = position,
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
    }, parent)

    round(card, 13)
    stroke(card, C.Border, 0.35)

    return card
end

--==================================================
-- GUI
--==================================================

local gui = new("ScreenGui", {
    Name = "ControlPanelGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

--==================================================
-- MAIN WINDOW
--==================================================

local window = new("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(540, 440),
    Position = UDim2.new(0.5, -270, 0.5, -220),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)

round(window, 18)
stroke(window, C.Border, 0.15, 1.2)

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
            (viewport.X - 20) / 540,
            (viewport.Y - 20) / 440
        ),
        0.4,
        0.9
    )
end

local viewportConnection

local function connectCamera()
    if viewportConnection then
        viewportConnection:Disconnect()
    end

    camera = workspace.CurrentCamera

    if camera then
        viewportConnection = camera:GetPropertyChangedSignal(
            "ViewportSize"
        ):Connect(updateScale)
    end

    updateScale()
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(connectCamera)
connectCamera()

--==================================================
-- HEADER
--==================================================

local header = new("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 64),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0,
}, window)

local headerLine = new("Frame", {
    Size = UDim2.new(1, 0, 0, 2),
    Position = UDim2.new(0, 0, 1, -2),
    BackgroundColor3 = C.Accent,
    BorderSizePixel = 0,
}, header)

gradient(headerLine, C.Blue, C.Purple, 0)

local headerIcon = new("ImageLabel", {
    Size = UDim2.fromOffset(42, 42),
    Position = UDim2.fromOffset(14, 11),
    BackgroundColor3 = C.Card,
    Image = SETTINGS.IconImage,
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, header)

round(headerIcon, 12)
stroke(headerIcon, C.Accent, 0.25, 1)

local headerGhost = makeLabel(
    headerIcon,
    "👻",
    UDim2.fromScale(1, 1),
    UDim2.fromScale(0, 0),
    25,
    C.Purple,
    Enum.Font.GothamBold
)

headerGhost.TextXAlignment = Enum.TextXAlignment.Center
headerGhost.Visible = SETTINGS.IconImage == "rbxassetid://0"

makeLabel(
    header,
    "MILLER PANEL",
    UDim2.fromOffset(230, 25),
    UDim2.fromOffset(66, 10),
    16,
    C.Text,
    Enum.Font.GothamBold
)

makeLabel(
    header,
    "ELITE CONTROL CENTER  •  V4",
    UDim2.fromOffset(230, 18),
    UDim2.fromOffset(67, 34),
    9,
    C.Muted
)

local headerTag = new("Frame", {
    Size = UDim2.fromOffset(94, 25),
    Position = UDim2.new(1, -108, 0, 19),
    BackgroundColor3 = C.Card,
    BorderSizePixel = 0,
}, header)

round(headerTag, 8)
stroke(headerTag, C.Border, 0.3)

local tagDot = new("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.fromOffset(9, 9),
    BackgroundColor3 = C.Green,
    BorderSizePixel = 0,
}, headerTag)

round(tagDot, 5)

local tagText = makeLabel(
    headerTag,
    "MILLER",
    UDim2.new(1, -25, 1, 0),
    UDim2.fromOffset(20, 0),
    9,
    C.Text,
    Enum.Font.GothamBold
)

--==================================================
-- WINDOW DRAGGING
--==================================================

local draggingWindow = false
local windowDragInput
local windowDragStart
local windowStartPosition

header.InputBegan:Connect(function(input)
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
    Name = "Navigation",
    Position = UDim2.fromOffset(0, 64),
    Size = UDim2.new(0, 112, 1, -64),
    BackgroundColor3 = C.Sidebar,
    BorderSizePixel = 0,
}, window)

makeLabel(
    sidebar,
    "MENU",
    UDim2.new(1, -20, 0, 20),
    UDim2.fromOffset(13, 13),
    9,
    C.Muted,
    Enum.Font.GothamBold
)

local function navButton(text, icon, y, active)
    local btn = new("TextButton", {
        Size = UDim2.new(1, -14, 0, 43),
        Position = UDim2.fromOffset(7, y),
        BackgroundColor3 = active and C.AccentDark or C.Sidebar,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, sidebar)

    round(btn, 10)

    local iconLabel = makeLabel(
        btn,
        icon,
        UDim2.fromOffset(25, 35),
        UDim2.fromOffset(5, 4),
        17,
        active and C.Text or C.Muted,
        Enum.Font.GothamBold
    )

    iconLabel.TextXAlignment = Enum.TextXAlignment.Center

    local title = makeLabel(
        btn,
        text,
        UDim2.new(1, -35, 1, 0),
        UDim2.fromOffset(33, 0),
        9,
        active and C.Text or C.Muted,
        Enum.Font.GothamSemibold
    )

    return btn
end

local homeTab = navButton("الرئيسية", "⌂", 43, true)
local playerTab = navButton("اللاعب", "◉", 92, false)
local antiTab = navButton("المضادات", "◈", 141, false)

local sidebarDivider = new("Frame", {
    Size = UDim2.new(1, -22, 0, 1),
    Position = UDim2.fromOffset(11, 205),
    BackgroundColor3 = C.Border,
    BorderSizePixel = 0,
}, sidebar)

makeLabel(
    sidebar,
    "DEVELOPER",
    UDim2.new(1, -18, 0, 18),
    UDim2.fromOffset(11, 218),
    8,
    C.Muted,
    Enum.Font.GothamBold
)

local developerMark = new("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.fromOffset(12, 250),
    BackgroundColor3 = C.Green,
    BorderSizePixel = 0,
}, sidebar)

round(developerMark, 5)

makeLabel(
    sidebar,
    "Miller",
    UDim2.new(1, -28, 0, 20),
    UDim2.fromOffset(23, 243),
    10,
    C.Text,
    Enum.Font.GothamBold
)

makeLabel(
    sidebar,
    "V4 PREMIUM",
    UDim2.new(1, -18, 0, 18),
    UDim2.fromOffset(11, 267),
    8,
    C.Accent
)

--==================================================
-- CONTENT
--==================================================

local content = new("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(112, 64),
    Size = UDim2.new(1, -112, 1, -64),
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

local homePage = createPage("Home")
local playerPage = createPage("Player")
local antiPage = createPage("Anti")

local function switchPage(pageName)
    homePage.Visible = pageName == "Home"
    playerPage.Visible = pageName == "Player"
    antiPage.Visible = pageName == "Anti"

    local function updateTab(tab, active)
        tween(tab, {
            BackgroundColor3 = active and C.AccentDark or C.Sidebar
        }, 0.15)

        for _, child in ipairs(tab:GetChildren()) do
            if child:IsA("TextLabel") then
                tween(child, {
                    TextColor3 = active and C.Text or C.Muted
                }, 0.15)
            end
        end
    end

    updateTab(homeTab, pageName == "Home")
    updateTab(playerTab, pageName == "Player")
    updateTab(antiTab, pageName == "Anti")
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

local posOriginalSpawn = CFrame.new(
    spawnPos.X,
    spawnPos.Y,
    spawnPos.Z
)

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

--==================================================
-- MALDIVES / VOID
--==================================================

local isVoidActive = false
local savedCFrame = nil

local function triggerVoidTeleport(duration)
    if isVoidActive then return end

    local character = player.Character or player.CharacterAdded:Wait()
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")

    if not rootPart then return end

    isVoidActive = true
    savedCFrame = rootPart.CFrame

    local ok, err = pcall(function()
        rootPart.CFrame = CFrame.new(
            9999999999,
            999999,
            rootPart.Position.Z
        )
    end)

    if not ok then
        warn("فشل الانتقال إلى الفويد:", err)
        isVoidActive = false
        savedCFrame = nil
        return
    end

    task.delay(duration or SETTINGS.VoidDuration, function()
        local currentChar = player.Character
        local currentRoot = currentChar and currentChar:FindFirstChild("HumanoidRootPart")

        if currentRoot and savedCFrame then
            pcall(function()
                currentRoot.CFrame = savedCFrame
            end)
        end

        isVoidActive = false
        savedCFrame = nil
    end)
end

--==================================================
-- HOME PAGE DESIGN
--==================================================

makeLabel(
    homePage,
    "لوحة التحكم",
    UDim2.new(1, -28, 0, 32),
    UDim2.fromOffset(15, 15),
    19,
    C.Text,
    Enum.Font.GothamBold
)

makeLabel(
    homePage,
    "أهلاً بك في مركز تحكم MILLER",
    UDim2.new(1, -28, 0, 20),
    UDim2.fromOffset(16, 45),
    10,
    C.Muted
)

-- Hero card

local hero = new("Frame", {
    Size = UDim2.new(1, -30, 0, 76),
    Position = UDim2.fromOffset(15, 76),
    BackgroundColor3 = C.AccentDark,
    BorderSizePixel = 0,
}, homePage)

round(hero, 14)
gradient(hero, Color3.fromRGB(85, 54, 170), Color3.fromRGB(35, 45, 91), 0)

makeLabel(
    hero,
    "MILLER CONTROL",
    UDim2.new(1, -25, 0, 24),
    UDim2.fromOffset(14, 12),
    14,
    C.Text,
    Enum.Font.GothamBold
)

makeLabel(
    hero,
    "Your tools. Your control.",
    UDim2.new(1, -25, 0, 19),
    UDim2.fromOffset(15, 39),
    9,
    Color3.fromRGB(220, 210, 255)
)

local heroIcon = makeLabel(
    hero,
    "✦",
    UDim2.fromOffset(48, 48),
    UDim2.new(1, -60, 0.5, -24),
    32,
    C.Text,
    Enum.Font.GothamBold
)

heroIcon.TextXAlignment = Enum.TextXAlignment.Center

makeLabel(
    homePage,
    "QUICK ACTIONS",
    UDim2.new(1, -30, 0, 20),
    UDim2.fromOffset(16, 164),
    9,
    C.Muted,
    Enum.Font.GothamBold
)

local function makeActionCard(y, title, description, icon, buttonText, accent)
    local card = makeCard(
        homePage,
        UDim2.new(1, -30, 0, 67),
        UDim2.fromOffset(15, y)
    )

    local iconBox = new("Frame", {
        Size = UDim2.fromOffset(43, 43),
        Position = UDim2.fromOffset(11, 12),
        BackgroundColor3 = accent,
        BackgroundTransparency = 0.82,
        BorderSizePixel = 0,
    }, card)

    round(iconBox, 11)

    local iconText = makeLabel(
        iconBox,
        icon,
        UDim2.fromScale(1, 1),
        UDim2.fromScale(0, 0),
        20,
        accent,
        Enum.Font.GothamBold
    )

    iconText.TextXAlignment = Enum.TextXAlignment.Center

    makeLabel(
        card,
        title,
        UDim2.new(1, -145, 0, 22),
        UDim2.fromOffset(64, 10),
        11,
        C.Text,
        Enum.Font.GothamBold
    )

    makeLabel(
        card,
        description,
        UDim2.new(1, -145, 0, 19),
        UDim2.fromOffset(64, 33),
        8,
        C.Muted
    )

    local btn = makeButton(
        card,
        buttonText,
        UDim2.fromOffset(67, 32),
        UDim2.new(1, -78, 0.5, -16),
        accent,
        9
    )

    return btn
end

local prisonBtn = makeActionCard(
    190,
    "الانتقال إلى السجن",
    "انتقال إلى موقع السجن المحدد",
    "⌖",
    "انتقال",
    C.Blue
)

local spawnBtn = makeActionCard(
    266,
    "الرجوع إلى السبون",
    "العودة إلى نقطة البداية",
    "⌂",
    "رجوع",
    C.Red
)

local maldivesBtn = makeActionCard(
    342,
    "المالديف",
    "الانتقال إلى الفويد والعودة بعد 3 ثوانٍ",
    "✦",
    "تشغيل",
    C.Purple
)

prisonBtn.Activated:Connect(function()
    teleportAndLock(posInsidePrison)
end)

spawnBtn.Activated:Connect(function()
    teleportAndLock(posOriginalSpawn)
end)

maldivesBtn.Activated:Connect(function()
    if isVoidActive then return end

    maldivesBtn.Text = "انتظر..."
    maldivesBtn.BackgroundColor3 = C.Red

    triggerVoidTeleport(SETTINGS.VoidDuration)

    task.delay(SETTINGS.VoidDuration + 0.2, function()
        if maldivesBtn and maldivesBtn.Parent then
            maldivesBtn.Text = "تشغيل"
            maldivesBtn.BackgroundColor3 = C.Purple
        end
    end)
end)

--==================================================
-- PLAYER PAGE
--==================================================

makeLabel(
    playerPage,
    "إدارة اللاعبين",
    UDim2.new(1, -28, 0, 30),
    UDim2.fromOffset(15, 13),
    18,
    C.Text,
    Enum.Font.GothamBold
)

makeLabel(
    playerPage,
    "ابحث عن لاعب أو اختره بالنقر عليه",
    UDim2.new(1, -28, 0, 20),
    UDim2.fromOffset(16, 42),
    9,
    C.Muted
)

local searchBox = new("TextBox", {
    Name = "PlayerSearch",
    Size = UDim2.new(1, -112, 0, 36),
    Position = UDim2.fromOffset(15, 70),
    BackgroundColor3 = C.Input,
    TextColor3 = C.Text,
    PlaceholderColor3 = C.Muted,
    PlaceholderText = "Username أو Display Name...",
    Text = "",
    TextSize = 10,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, playerPage)

round(searchBox, 9)
stroke(searchBox, C.Border, 0.25)

local searchBtn = makeButton(
    playerPage,
    "بحث",
    UDim2.fromOffset(82, 36),
    UDim2.new(1, -97, 0, 70),
    C.Accent,
    10
)

--==================================================
-- PLAYER PROFILE
--==================================================

local profileCard = makeCard(
    playerPage,
    UDim2.new(1, -30, 0, 83),
    UDim2.fromOffset(15, 118)
)

local avatar = new("ImageLabel", {
    Name = "Avatar",
    Size = UDim2.fromOffset(59, 59),
    Position = UDim2.fromOffset(11, 12),
    BackgroundColor3 = C.Input,
    Image = "",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, profileCard)

round(avatar, 11)

local nameLabel = makeLabel(
    profileCard,
    "لم يتم تحديد لاعب",
    UDim2.new(1, -90, 0, 23),
    UDim2.fromOffset(82, 10),
    12,
    C.Text,
    Enum.Font.GothamBold
)

local usernameLabel = makeLabel(
    profileCard,
    "Username: —",
    UDim2.new(1, -90, 0, 19),
    UDim2.fromOffset(82, 33),
    9,
    C.Muted
)

local inventoryCountLabel = makeLabel(
    profileCard,
    "الأدوات: —",
    UDim2.new(1, -90, 0, 19),
    UDim2.fromOffset(82, 53),
    9,
    C.Green
)

makeLabel(
    playerPage,
    "INVENTORY",
    UDim2.new(1, -30, 0, 18),
    UDim2.fromOffset(16, 210),
    9,
    C.Muted,
    Enum.Font.GothamBold
)

local inventoryList = new("ScrollingFrame", {
    Name = "InventoryList",
    Size = UDim2.new(1, -30, 0, 75),
    Position = UDim2.fromOffset(15, 232),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.Accent,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, playerPage)

round(inventoryList, 10)
stroke(inventoryList, C.Border, 0.3)

new("UIPadding", {
    PaddingTop = UDim.new(0, 5),
    PaddingBottom = UDim.new(0, 5),
    PaddingLeft = UDim.new(0, 7),
    PaddingRight = UDim.new(0, 7),
}, inventoryList)

new("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, inventoryList)

--==================================================
-- INVENTORY FUNCTIONS
--==================================================

local function clearInventory()
    for _, child in ipairs(inventoryList:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

local function addInventoryItem(text, color)
    local itemLabel = new("TextLabel", {
        Size = UDim2.new(1, -4, 0, 24),
        BackgroundColor3 = C.Card,
        BackgroundTransparency = 0.15,
        Text = "   " .. text,
        TextColor3 = color or C.Text,
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
    }, inventoryList)

    round(itemLabel, 6)
end

--==================================================
-- PLAYER SEARCH
--==================================================

local function findPlayer(name)
    name = name:match("^%s*(.-)%s*$")

    if name == "" then return nil end

    for _, target in ipairs(Players:GetPlayers()) do
        if target.Name:lower() == name:lower()
            or target.DisplayName:lower() == name:lower() then
            return target
        end
    end

    local match = nil

    for _, target in ipairs(Players:GetPlayers()) do
        if target.Name:lower():find(name:lower(), 1, true)
            or target.DisplayName:lower():find(name:lower(), 1, true) then

            if match then return nil end
            match = target
        end
    end

    return match
end

local function inspectPlayer()
    clearInventory()

    local target = findPlayer(searchBox.Text)

    if not target then
        avatar.Image = ""
        nameLabel.Text = "اللاعب غير موجود"
        usernameLabel.Text = "تحقق من الاسم"
        inventoryCountLabel.Text = "الأدوات: —"

        addInventoryItem(
            "لم يتم العثور على لاعب مطابق",
            C.Red
        )

        return
    end

    nameLabel.Text = target.DisplayName
    usernameLabel.Text = "@" .. target.Name
    inventoryCountLabel.Text = "جارٍ تحميل البيانات..."

    task.spawn(function()
        local success, imageUrl = pcall(function()
            local url = Players:GetUserThumbnailAsync(
                target.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size150x150
            )

            return url
        end)

        if success and target.Parent == Players then
            avatar.Image = imageUrl
        end
    end)

    local items = {}
    local backpack = target:FindFirstChildOfClass("Backpack")

    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then
                table.insert(items, item.Name)
            end
        end
    end

    local character = target.Character

    if character then
        for _, item in ipairs(character:GetChildren()) do
            if item:IsA("Tool") then
                table.insert(items, item.Name)
            end
        end
    end

    inventoryCountLabel.Text = "الأدوات الظاهرة: " .. #items

    if #items == 0 then
        addInventoryItem(
            "لا توجد أدوات ظاهرة أو المحتويات غير متاحة",
            C.Muted
        )
    else
        for _, itemName in ipairs(items) do
            addInventoryItem("◆   " .. itemName, C.Text)
        end
    end
end

searchBtn.Activated:Connect(inspectPlayer)

searchBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        inspectPlayer()
    end
end)

--==================================================
-- TARGET SELECTOR
--==================================================

local selectingTarget = false
local selectedTarget = nil

local targetStatus = makeLabel(
    playerPage,
    "الهدف الحالي: لا يوجد",
    UDim2.new(1, -30, 0, 20),
    UDim2.fromOffset(16, 313),
    9,
    C.Muted
)

local targetSelectButton = makeButton(
    playerPage,
    "⌖    تحديد لاعب بالنقر",
    UDim2.new(1, -30, 0, 34),
    UDim2.fromOffset(15, 340),
    C.Accent,
    10
)

local function getPlayerFromTarget(part)
    if not part then return nil end

    local model = part:FindFirstAncestorOfClass("Model")
    if not model then return nil end

    return Players:GetPlayerFromCharacter(model)
end

targetSelectButton.Activated:Connect(function()
    selectingTarget = not selectingTarget

    if selectingTarget then
        targetSelectButton.Text = "وضع التحديد مفعّل"
        targetSelectButton.BackgroundColor3 = C.Green
    else
        targetSelectButton.Text = "⌖    تحديد لاعب بالنقر"
        targetSelectButton.BackgroundColor3 = C.Accent
    end
end)

mouse.Button1Down:Connect(function()
    if not selectingTarget then return end
    if UserInputService:GetFocusedTextBox() then return end

    local target = getPlayerFromTarget(mouse.Target)

    if not target or target == player then return end

    selectedTarget = target
    selectingTarget = false

    searchBox.Text = target.Name
    targetStatus.Text = "الهدف الحالي: " .. target.DisplayName

    targetSelectButton.Text = "⌖    تحديد لاعب بالنقر"
    targetSelectButton.BackgroundColor3 = C.Accent

    switchPage("Player")
    inspectPlayer()
end)

Players.PlayerRemoving:Connect(function(leavingPlayer)
    if selectedTarget == leavingPlayer then
        selectedTarget = nil
        targetStatus.Text = "الهدف الحالي: لا يوجد"
    end
end)

--==================================================
-- ANTI PAGE - MINIMAL DESIGN
--==================================================

makeLabel(
    antiPage,
    "المضادات",
    UDim2.new(1, -30, 0, 32),
    UDim2.fromOffset(15, 17),
    19,
    C.Text,
    Enum.Font.GothamBold
)

makeLabel(
    antiPage,
    "إعدادات الحماية",
    UDim2.new(1, -30, 0, 20),
    UDim2.fromOffset(16, 48),
    9,
    C.Muted
)

local antiCard = makeCard(
    antiPage,
    UDim2.new(1, -30, 0, 105),
    UDim2.fromOffset(15, 91)
)

local antiIconBox = new("Frame", {
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.fromOffset(13, 27),
    BackgroundColor3 = C.Purple,
    BackgroundTransparency = 0.82,
    BorderSizePixel = 0,
}, antiCard)

round(antiIconBox, 12)

local antiIconText = makeLabel(
    antiIconBox,
    "◈",
    UDim2.fromScale(1, 1),
    UDim2.fromScale(0, 0),
    23,
    C.Purple,
    Enum.Font.GothamBold
)

antiIconText.TextXAlignment = Enum.TextXAlignment.Center

makeLabel(
    antiCard,
    "مضاد السوط",
    UDim2.new(1, -145, 0, 25),
    UDim2.fromOffset(72, 25),
    13,
    C.Text,
    Enum.Font.GothamBold
)

makeLabel(
    antiCard,
    "مقاومة الدفع والحركة القسرية",
    UDim2.new(1, -145, 0, 20),
    UDim2.fromOffset(73, 50),
    8,
    C.Muted
)

local antiEnabled = false

local antiButton = makeButton(
    antiCard,
    "تشغيل",
    UDim2.fromOffset(78, 36),
    UDim2.new(1, -91, 0.5, -18),
    C.Green,
    10
)

--==================================================
-- ANTI-WHIP PROTECTION
--==================================================

local antiConnection = nil

local function stopAntiWhip()
    if antiConnection then
        antiConnection:Disconnect()
        antiConnection = nil
    end

    antiEnabled = false

    antiButton.Text = "تشغيل"
    antiButton.BackgroundColor3 = C.Green
end

local function startAntiWhip()
    if antiConnection then
        antiConnection:Disconnect()
        antiConnection = nil
    end

    antiEnabled = true

    antiButton.Text = "إيقاف"
    antiButton.BackgroundColor3 = C.Red

    -- حماية حالات السقوط
    local function protectCharacter(character)
        local humanoid = character:WaitForChild("Humanoid", 5)
        if not humanoid then return end

        humanoid:SetStateEnabled(
            Enum.HumanoidStateType.FallingDown,
            false
        )

        humanoid:SetStateEnabled(
            Enum.HumanoidStateType.Ragdoll,
            false
        )

        humanoid:SetStateEnabled(
            Enum.HumanoidStateType.PlatformStanding,
            false
        )

        humanoid.PlatformStand = false
    end

    if player.Character then
        task.spawn(protectCharacter, player.Character)
    end

    -- إلغاء الدفع الأفقي الزائد باستمرار
    antiConnection = RunService.PreSimulation:Connect(function()
        if not antiEnabled then return end

        local character = player.Character
        if not character then return end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")

        if not humanoid or not root then return end
        if humanoid.Health <= 0 then return end

        -- منع السقوط
        humanoid.PlatformStand = false

        local state = humanoid:GetState()

        if state == Enum.HumanoidStateType.FallingDown
            or state == Enum.HumanoidStateType.Ragdoll
            or state == Enum.HumanoidStateType.PlatformStanding then

            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end

        -- السرعة الأفقية الطبيعية للاعب
        local expectedVelocity =
            humanoid.MoveDirection * humanoid.WalkSpeed

        local currentVelocity = root.AssemblyLinearVelocity

        -- إزالة أي سرعة أفقية إضافية ناتجة عن الضرب
        -- مع الحفاظ على السرعة العمودية للقفز
        root.AssemblyLinearVelocity = Vector3.new(
            expectedVelocity.X,
            currentVelocity.Y,
            expectedVelocity.Z
        )

        -- منع الدوران الناتج عن الضرب
        root.AssemblyAngularVelocity = Vector3.zero
    end)
end

antiButton.Activated:Connect(function()
    if antiEnabled then
        stopAntiWhip()
    else
        startAntiWhip()
    end
end)

--==================================================
-- RESPAWN HANDLING
--==================================================

player.CharacterAdded:Connect(function(character)
    if antiEnabled then
        task.wait(0.5)

        if antiEnabled then
            startAntiWhip()
        end
    end
end)

--==================================================
-- FLOATING ICON
--==================================================

local toggleBtn = new("ImageButton", {
    Name = "ToggleButton",
    Size = UDim2.fromOffset(54, 54),
    Position = UDim2.new(0, 16, 0.5, -27),
    BackgroundColor3 = C.Panel,
    Image = SETTINGS.IconImage,
    ScaleType = Enum.ScaleType.Crop,
    AutoButtonColor = false,
    BorderSizePixel = 0,
    Active = true,
}, gui)

round(toggleBtn, 17)
stroke(toggleBtn, C.Accent, 0, 2)

local ghostFallback = makeLabel(
    toggleBtn,
    "👻",
    UDim2.fromScale(1, 1),
    UDim2.fromScale(0, 0),
    29,
    C.Purple,
    Enum.Font.GothamBold
)

ghostFallback.TextXAlignment = Enum.TextXAlignment.Center
ghostFallback.Visible = SETTINGS.IconImage == "rbxassetid://0"

--==================================================
-- ICON DRAGGING
--==================================================

local draggingToggle = false
local toggleDragInput
local toggleDragStart
local toggleStartPosition
local toggleMoved = false

toggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        draggingToggle = true
        toggleDragInput = input
        toggleDragStart = input.Position
        toggleStartPosition = toggleBtn.Position
        toggleMoved = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not draggingToggle then return end

    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input ~= toggleDragInput then
        return
    end

    local delta = input.Position - toggleDragStart

    if delta.Magnitude > 5 then
        toggleMoved = true
    end

    camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize

    local newX = toggleStartPosition.X.Offset + delta.X
    local newY = toggleStartPosition.Y.Offset + delta.Y

    newX = math.clamp(
        newX,
        0,
        viewport.X - toggleBtn.AbsoluteSize.X
    )

    newY = math.clamp(
        newY,
        0,
        viewport.Y - toggleBtn.AbsoluteSize.Y
    )

    toggleBtn.Position = UDim2.fromOffset(newX, newY)
end)

--==================================================
-- OPEN / CLOSE
--==================================================

local function toggleWindow()
    window.Visible = not window.Visible

    if window.Visible then
        tween(toggleBtn, {
            BackgroundColor3 = C.Panel
        }, 0.15)
    else
        tween(toggleBtn, {
            BackgroundColor3 = C.AccentDark
        }, 0.15)
    end
end

toggleBtn.Activated:Connect(function()
    -- يتم التعامل مع النقر بعد فحص السحب
end)

UserInputService.InputEnded:Connect(function(input)
    if not draggingToggle then return end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        if not toggleMoved then
            toggleWindow()
        end

        draggingToggle = false
        toggleDragInput = nil
    end
end)

--==================================================
-- INITIALIZATION
--==================================================

switchPage("Home")

print("====================================")
print("MILLER PANEL V4 LOADED")
print("Developer: Miller")
print("Theme: ELITE CONTROL CENTER")
print("Anti-Whip: ACTIVE SYSTEM READY")
print("====================================")
