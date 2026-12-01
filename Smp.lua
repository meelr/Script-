
--==================================================
-- MILLER PANEL V3 | PREMIUM CONTROL CENTER
-- Developer: Miller
-- Status: Script Under Testing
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

local COLORS = {
    Background = Color3.fromRGB(10, 11, 18),
    Panel = Color3.fromRGB(17, 19, 30),
    Sidebar = Color3.fromRGB(13, 15, 25),
    Card = Color3.fromRGB(24, 27, 42),
    Input = Color3.fromRGB(20, 23, 36),

    Accent = Color3.fromRGB(145, 95, 255),
    AccentDark = Color3.fromRGB(92, 55, 190),
    Blue = Color3.fromRGB(75, 145, 255),
    Green = Color3.fromRGB(48, 210, 150),
    Red = Color3.fromRGB(245, 78, 105),
    Purple = Color3.fromRGB(180, 110, 255),

    Text = Color3.fromRGB(245, 245, 255),
    Muted = Color3.fromRGB(135, 145, 170),
    Border = Color3.fromRGB(48, 48, 72),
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

local function outline(obj, color, transparency, thickness)
    new("UIStroke", {
        Color = color or COLORS.Border,
        Transparency = transparency or 0,
        Thickness = thickness or 1
    }, obj)
end

local function tween(obj, properties, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    ):Play()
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
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, parent)

    round(btn, 9)

    btn.MouseEnter:Connect(function()
        tween(btn, {
            BackgroundTransparency = 0.12
        }, 0.15)
    end)

    btn.MouseLeave:Connect(function()
        tween(btn, {
            BackgroundTransparency = 0
        }, 0.15)
    end)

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
-- MAIN WINDOW
--==================================================

local window = new("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(510, 420),
    Position = UDim2.new(0.5, -255, 0.5, -210),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)

round(window, 16)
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
            (viewport.X - 20) / 510,
            (viewport.Y - 20) / 420
        ),
        0.45,
        0.9
    )
end

updateScale()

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

--==================================================
-- TOP BAR
--==================================================

local topbar = new("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, window)

new("Frame", {
    Size = UDim2.new(1, 0, 0, 2),
    Position = UDim2.new(0, 0, 1, -2),
    BackgroundColor3 = COLORS.Accent,
    BorderSizePixel = 0,
}, topbar)

local topIcon = new("ImageLabel", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.fromOffset(12, 10),
    BackgroundColor3 = COLORS.Card,
    Image = SETTINGS.IconImage,
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, topbar)

round(topIcon, 10)
outline(topIcon, COLORS.Accent, 0.2)

label(topbar, "MILLER PANEL", UDim2.fromOffset(190, 24), UDim2.fromOffset(55, 8), 14, COLORS.Text)
label(topbar, "PREMIUM CONTROL CENTER  /  V3", UDim2.fromOffset(220, 18), UDim2.fromOffset(55, 30), 8, COLORS.Muted)
label(topbar, "DEVELOPED BY MILLER", UDim2.fromOffset(140, 24), UDim2.new(1, -150, 0, 15), 8, COLORS.Muted)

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
    Position = UDim2.fromOffset(0, 54),
    Size = UDim2.new(0, 145, 1, -54),
    BackgroundColor3 = COLORS.Sidebar,
    BorderSizePixel = 0,
}, window)

label(sidebar, "NAVIGATION", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(12, 12), 9, COLORS.Muted)

local homeTab = makeButton(
    sidebar, "⌂    الرئيسية",
    UDim2.new(1, -16, 0, 37),
    UDim2.fromOffset(8, 43),
    COLORS.Accent
)

local playerTab = makeButton(
    sidebar, "◉    صفحة اللاعب",
    UDim2.new(1, -16, 0, 37),
    UDim2.fromOffset(8, 86),
    COLORS.Card
)

local antiTab = makeButton(
    sidebar, "◈    المضادات",
    UDim2.new(1, -16, 0, 37),
    UDim2.fromOffset(8, 129),
    COLORS.Card
)

new("Frame", {
    Size = UDim2.new(1, -20, 0, 1),
    Position = UDim2.fromOffset(10, 184),
    BackgroundColor3 = COLORS.Border,
    BorderSizePixel = 0,
}, sidebar)

label(sidebar, "DEVELOPER", UDim2.new(1, -20, 0, 20), UDim2.fromOffset(12, 197), 9, COLORS.Muted)

local statusDot = new("Frame", {
    Size = UDim2.fromOffset(7, 7),
    Position = UDim2.fromOffset(13, 231),
    BackgroundColor3 = COLORS.Green,
    BorderSizePixel = 0,
}, sidebar)

round(statusDot, 5)

label(sidebar, "المطور ميلر", UDim2.new(1, -30, 0, 22), UDim2.fromOffset(25, 223), 10, COLORS.Text)
label(sidebar, "V3 • UNDER TEST", UDim2.new(1, -18, 0, 24), UDim2.fromOffset(11, 250), 9, COLORS.Accent)

--==================================================
-- CONTENT
--==================================================

local content = new("Frame", {
    Name = "PageContainer",
    Position = UDim2.fromOffset(145, 54),
    Size = UDim2.new(1, -145, 1, -54),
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
-- HOME PAGE
--==================================================

label(
    homePage,
    "لوحة التحكم",
    UDim2.new(1, -24, 0, 30),
    UDim2.fromOffset(12, 12),
    18,
    COLORS.Text
)

label(
    homePage,
    "اختر العملية التي تريد تنفيذها",
    UDim2.new(1, -24, 0, 20),
    UDim2.fromOffset(12, 42),
    10,
    COLORS.Muted
)

local function makeActionCard(y, title, description, buttonText, accent)
    local card = new("Frame", {
        Size = UDim2.new(1, -24, 0, 82),
        Position = UDim2.fromOffset(12, y),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, homePage)

    round(card, 12)
    outline(card, COLORS.Border, 0.25)

    new("Frame", {
        Size = UDim2.fromOffset(3, 52),
        Position = UDim2.fromOffset(0, 15),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
    }, card)

    label(
        card,
        title,
        UDim2.new(1, -115, 0, 25),
        UDim2.fromOffset(13, 10),
        12,
        COLORS.Text
    )

    label(
        card,
        description,
        UDim2.new(1, -115, 0, 25),
        UDim2.fromOffset(13, 38),
        9,
        COLORS.Muted
    )

    return makeButton(
        card,
        buttonText,
        UDim2.fromOffset(82, 35),
        UDim2.new(1, -94, 0.5, -17),
        accent
    )
end

local prisonBtn = makeActionCard(
    75,
    "الانتقال إلى السجن",
    "الانتقال إلى الإحداثيات المحددة للسجن",
    "انتقال",
    COLORS.Blue
)

local spawnBtn = makeActionCard(
    166,
    "الرجوع إلى السبون",
    "العودة إلى نقطة السبون الأصلية",
    "رجوع",
    COLORS.Red
)

local maldivesBtn = makeActionCard(
    257,
    "المالديف",
    "الانتقال إلى الفويد والعودة بعد 3 ثوانٍ",
    "تشغيل",
    COLORS.Purple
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
    maldivesBtn.BackgroundColor3 = COLORS.Red

    triggerVoidTeleport(SETTINGS.VoidDuration)

    task.delay(SETTINGS.VoidDuration + 0.2, function()
        if maldivesBtn and maldivesBtn.Parent then
            maldivesBtn.Text = "تشغيل"
            maldivesBtn.BackgroundColor3 = COLORS.Purple
        end
    end)
end)

--==================================================
-- PLAYER PAGE
--==================================================

label(
    playerPage,
    "صفحة اللاعب",
    UDim2.new(1, -24, 0, 30),
    UDim2.fromOffset(12, 10),
    18,
    COLORS.Text
)

label(
    playerPage,
    "ابحث عن لاعب في السيرفر الحالي",
    UDim2.new(1, -24, 0, 20),
    UDim2.fromOffset(12, 39),
    10,
    COLORS.Muted
)

local searchBox = new("TextBox", {
    Name = "PlayerSearch",
    Size = UDim2.new(1, -106, 0, 34),
    Position = UDim2.fromOffset(12, 66),
    BackgroundColor3 = COLORS.Input,
    TextColor3 = COLORS.Text,
    PlaceholderColor3 = COLORS.Muted,
    PlaceholderText = "Username أو Display Name...",
    Text = "",
    TextSize = 10,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, playerPage)

round(searchBox, 8)
outline(searchBox, COLORS.Border)

local searchBtn = makeButton(
    playerPage,
    "بحث",
    UDim2.fromOffset(76, 34),
    UDim2.new(1, -88, 0, 66),
    COLORS.Accent
)

--==================================================
-- PROFILE
--==================================================

local profileCard = new("Frame", {
    Size = UDim2.new(1, -24, 0, 88),
    Position = UDim2.fromOffset(12, 110),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, playerPage)

round(profileCard, 11)
outline(profileCard, COLORS.Border, 0.25)

local avatar = new("ImageLabel", {
    Name = "Avatar",
    Size = UDim2.fromOffset(62, 62),
    Position = UDim2.fromOffset(10, 13),
    BackgroundColor3 = COLORS.Card,
    Image = "",
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
}, profileCard)

round(avatar, 10)

local nameLabel = label(
    profileCard,
    "لم يتم تحديد لاعب",
    UDim2.new(1, -90, 0, 23),
    UDim2.fromOffset(82, 10),
    12,
    COLORS.Text
)

local usernameLabel = label(
    profileCard,
    "Username: —",
    UDim2.new(1, -90, 0, 20),
    UDim2.fromOffset(82, 34),
    10,
    COLORS.Muted
)

local inventoryCountLabel = label(
    profileCard,
    "الأدوات: —",
    UDim2.new(1, -90, 0, 20),
    UDim2.fromOffset(82, 56),
    9,
    COLORS.Green
)

label(
    playerPage,
    "INVENTORY",
    UDim2.new(1, -24, 0, 18),
    UDim2.fromOffset(12, 205),
    9,
    COLORS.Muted
)

local inventoryList = new("ScrollingFrame", {
    Name = "InventoryList",
    Size = UDim2.new(1, -24, 0, 76),
    Position = UDim2.fromOffset(12, 225),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COLORS.Accent,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, playerPage)

round(inventoryList, 9)
outline(inventoryList, COLORS.Border, 0.25)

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
        BackgroundColor3 = COLORS.Card,
        BackgroundTransparency = 0.15,
        Text = "   " .. text,
        TextColor3 = color or COLORS.Text,
        TextSize = 10,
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
            COLORS.Red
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
            COLORS.Muted
        )
    else
        for _, itemName in ipairs(items) do
            addInventoryItem("◆   " .. itemName, COLORS.Text)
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

local targetStatus = label(
    playerPage,
    "الهدف الحالي: لا يوجد",
    UDim2.new(1, -32, 0, 22),
    UDim2.fromOffset(16, 310),
    10,
    COLORS.Muted
)

local targetSelectButton = makeButton(
    playerPage,
    "تحديد لاعب بالنقر",
    UDim2.new(1, -32, 0, 30),
    UDim2.fromOffset(16, 336),
    COLORS.Accent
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
        targetSelectButton.BackgroundColor3 = COLORS.Green
    else
        targetSelectButton.Text = "تحديد لاعب بالنقر"
        targetSelectButton.BackgroundColor3 = COLORS.Accent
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

    targetSelectButton.Text = "تحديد لاعب بالنقر"
    targetSelectButton.BackgroundColor3 = COLORS.Accent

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
-- ANTI PAGE
--==================================================

label(
    antiPage,
    "المضادات",
    UDim2.new(1, -24, 0, 30),
    UDim2.fromOffset(12, 12),
    18,
    COLORS.Text
)

label(
    antiPage,
    "أنظمة الحماية ومقاومة التأثيرات",
    UDim2.new(1, -24, 0, 20),
    UDim2.fromOffset(12, 42),
    10,
    COLORS.Muted
)

local antiCard = new("Frame", {
    Name = "AntiWhipCard",
    Size = UDim2.new(1, -24, 0, 112),
    Position = UDim2.fromOffset(12, 77),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, antiPage)

round(antiCard, 12)
outline(antiCard, COLORS.Border, 0.25)

new("Frame", {
    Size = UDim2.fromOffset(3, 75),
    Position = UDim2.fromOffset(0, 18),
    BackgroundColor3 = COLORS.Purple,
    BorderSizePixel = 0,
}, antiCard)

label(
    antiCard,
    "مضاد السوط",
    UDim2.new(1, -120, 0, 25),
    UDim2.fromOffset(13, 12),
    13,
    COLORS.Text
)

label(
    antiCard,
    "مقاومة الاندفاع والدفع",
    UDim2.new(1, -120, 0, 25),
    UDim2.fromOffset(13, 40),
    9,
    COLORS.Muted
)

local antiEnabled = false

local antiButton = makeButton(
    antiCard,
    "تشغيل",
    UDim2.fromOffset(86, 36),
    UDim2.new(1, -98, 0.5, -18),
    COLORS.Green
)

local antiStatusCard = new("Frame", {
    Size = UDim2.new(1, -24, 0, 95),
    Position = UDim2.fromOffset(12, 201),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, antiPage)

round(antiStatusCard, 11)
outline(antiStatusCard, COLORS.Border, 0.25)

label(
    antiStatusCard,
    "ANTI-WHIP STATUS",
    UDim2.new(1, -24, 0, 20),
    UDim2.fromOffset(12, 8),
    9,
    COLORS.Muted
)

local antiStatus = label(
    antiStatusCard,
    "الحالة: متوقف",
    UDim2.new(1, -24, 0, 24),
    UDim2.fromOffset(12, 31),
    11,
    COLORS.Red
)

local speedLabel = label(
    antiStatusCard,
    "مقاومة الدفع: غير مفعّلة",
    UDim2.new(1, -24, 0, 22),
    UDim2.fromOffset(12, 57),
    10,
    COLORS.Text
)

--==================================================
-- ANTI-WHIP PROTECTION
--==================================================

local antiConnection = nil

local KNOCKBACK_THRESHOLD = 18
local ROTATION_THRESHOLD = 2.5

local function stopAntiWhip()
    if antiConnection then
        antiConnection:Disconnect()
        antiConnection = nil
    end

    antiEnabled = false

    antiButton.Text = "تشغيل"
    antiButton.BackgroundColor3 = COLORS.Green

    antiStatus.Text = "الحالة: متوقف"
    antiStatus.TextColor3 = COLORS.Red

    speedLabel.Text = "مقاومة الدفع: غير مفعّلة"
end

local function startAntiWhip()
    if antiConnection then
        antiConnection:Disconnect()
        antiConnection = nil
    end

    antiEnabled = true

    antiButton.Text = "إيقاف"
    antiButton.BackgroundColor3 = COLORS.Red

    antiStatus.Text = "الحالة: الحماية تعمل"
    antiStatus.TextColor3 = COLORS.Green

    speedLabel.Text = "مقاومة الاندفاع والدوران مفعّلة"

    antiConnection = RunService.Heartbeat:Connect(function()
        if not antiEnabled then return end

        local character = player.Character
        if not character then return end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")

        if not humanoid or not root then return end
        if humanoid.Health <= 0 then return end

        -- منع سقوط الشخصية بسبب ضربة السوط
        humanoid.PlatformStand = false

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

        local state = humanoid:GetState()

        if state == Enum.HumanoidStateType.FallingDown
            or state == Enum.HumanoidStateType.Ragdoll
            or state == Enum.HumanoidStateType.PlatformStanding then

            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end

        local currentVelocity = root.AssemblyLinearVelocity

        local expectedVelocity =
            humanoid.MoveDirection * humanoid.WalkSpeed

        local horizontalVelocity = Vector3.new(
            currentVelocity.X,
            0,
            currentVelocity.Z
        )

        local extraVelocity = horizontalVelocity - expectedVelocity

        if extraVelocity.Magnitude > KNOCKBACK_THRESHOLD then
            root.AssemblyLinearVelocity = Vector3.new(
                expectedVelocity.X,
                currentVelocity.Y,
                expectedVelocity.Z
            )
        end

        local angularVelocity = root.AssemblyAngularVelocity

        if angularVelocity.Magnitude > ROTATION_THRESHOLD then
            root.AssemblyAngularVelocity = Vector3.zero
        end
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

player.CharacterAdded:Connect(function()
    if antiEnabled then
        task.wait(1)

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
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 15, 0.5, -26),
    BackgroundColor3 = COLORS.Panel,
    Image = SETTINGS.IconImage,
    ScaleType = Enum.ScaleType.Crop,
    AutoButtonColor = false,
    BorderSizePixel = 0,
    Active = true,
}, gui)

round(toggleBtn, 16)
outline(toggleBtn, COLORS.Accent, 0, 2)

-- Ghost fallback when no image ID is configured
local ghostFallback = new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "👻",
    TextSize = 29,
    Font = Enum.Font.GothamBold,
    TextColor3 = COLORS.Purple,
    Visible = SETTINGS.IconImage == "rbxassetid://0",
}, toggleBtn)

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
            BackgroundColor3 = COLORS.Panel
        }, 0.15)

        toggleBtn.Rotation = 0
    else
        tween(toggleBtn, {
            BackgroundColor3 = COLORS.AccentDark
        }, 0.15)
    end
end

toggleBtn.Activated:Connect(function()
    -- The actual click is handled after drag detection.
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
print("MILLER PANEL V3 LOADED")
print("Developer: Miller")
print("Theme: PREMIUM PURPLE")
print("Status: Script Under Testing")
print("====================================")
