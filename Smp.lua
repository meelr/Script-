--==================================================
-- MILLER PANEL V2 | CONTROL CENTER
-- Developer: Miller
-- Status: Script Under Testing
--==================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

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

--==================================================
-- ACTION CARDS
--==================================================

label(homePage, "الصفحة الرئيسية", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 12), 18, COLORS.Text)
label(homePage, "اختَر العملية التي تريد تنفيذها", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 42), 10, COLORS.Muted)

local function makeActionCard(y, title, description, buttonText, accent)
    local card = new("Frame", {
        Size = UDim2.new(1, -24, 0, 76),
        Position = UDim2.fromOffset(12, y),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, homePage)

    round(card, 11)
    outline(card, COLORS.Border)

    new("Frame", {
        Size = UDim2.fromOffset(3, 46),
        Position = UDim2.fromOffset(0, 15),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
    }, card)

    label(card, title, UDim2.new(1, -115, 0, 25), UDim2.fromOffset(12, 9), 12, COLORS.Text)
    label(card, description, UDim2.new(1, -115, 0, 22), UDim2.fromOffset(12, 36), 9, COLORS.Muted)

    return makeButton(card, buttonText, UDim2.fromOffset(82, 34), UDim2.new(1, -94, 0.5, -17), accent)
end

local prisonBtn = makeActionCard(75, "الانتقال إلى السجن", "الإحداثيات المحددة للسجن", "انتقال", COLORS.Blue)
local spawnBtn = makeActionCard(160, "الرجوع إلى السبون", "العودة إلى نقطة السبون", "رجوع", COLORS.Red)
local targetBtn = makeActionCard(245, "الإحداثيات الجديدة", "الانتقال إلى الموقع المحدد", "انتقال", COLORS.Green)

prisonBtn.Activated:Connect(function()
    teleportAndLock(posInsidePrison)
end)

spawnBtn.Activated:Connect(function()
    teleportAndLock(posOriginalSpawn)
end)

targetBtn.Activated:Connect(function()
    teleportAndLock(targetCoord)
end)

--==================================================
-- PLAYER PAGE
--==================================================

label(playerPage, "صفحة اللاعب", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 10), 18, COLORS.Text)
label(playerPage, "ابحث عن لاعب في السيرفر الحالي", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 39), 10, COLORS.Muted)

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

local searchBtn = makeButton(playerPage, "بحث", UDim2.fromOffset(76, 34), UDim2.new(1, -88, 0, 66), COLORS.Accent)

--==================================================
-- PROFILE
--==================================================

local profileCard = new("Frame", {
    Size = UDim2.new(1, -24, 0, 88),
    Position = UDim2.fromOffset(12, 110),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, playerPage)

round(profileCard, 10)
outline(profileCard, COLORS.Border)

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

local nameLabel = label(profileCard, "لم يتم تحديد لاعب", UDim2.new(1, -90, 0, 23), UDim2.fromOffset(82, 10), 12, COLORS.Text)
local usernameLabel = label(profileCard, "Username: —", UDim2.new(1, -90, 0, 20), UDim2.fromOffset(82, 34), 10, COLORS.Muted)
local inventoryCountLabel = label(profileCard, "الأدوات: —", UDim2.new(1, -90, 0, 20), UDim2.fromOffset(82, 56), 9, COLORS.Green)

label(playerPage, "INVENTORY", UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 205), 9, COLORS.Muted)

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
outline(inventoryList, COLORS.Border)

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

        addInventoryItem("لم يتم العثور على لاعب مطابق", COLORS.Red)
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
        addInventoryItem("لا توجد أدوات ظاهرة أو المحتويات غير متاحة", COLORS.Muted)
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

local targetStatus = label(playerPage, "الهدف الحالي: لا يوجد", UDim2.new(1, -32, 0, 22), UDim2.fromOffset(16, 310), 10, COLORS.Muted)

local targetSelectButton = makeButton(playerPage, "تحديد لاعب بالنقر", UDim2.new(1, -32, 0, 30), UDim2.fromOffset(16, 336), COLORS.Accent)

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

local antiScroll = new("ScrollingFrame", {
    Name = "AntiScroll",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.Accent,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, antiPage)

label(antiScroll, "المضادات", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 12), 18, COLORS.Text)
label(antiScroll, "أنظمة الحماية ومقاومة التأثيرات", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 42), 10, COLORS.Muted)

local antiCard = new("Frame", {
    Name = "AntiWhipCard",
    Size = UDim2.new(1, -24, 0, 112),
    Position = UDim2.fromOffset(12, 77),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, antiScroll)

round(antiCard, 12)
outline(antiCard, COLORS.Border)

new("Frame", {
    Size = UDim2.fromOffset(3, 75),
    Position = UDim2.fromOffset(0, 18),
    BackgroundColor3 = COLORS.Purple,
    BorderSizePixel = 0,
}, antiCard)

label(antiCard, "مضاد السوط", UDim2.new(1, -120, 0, 25), UDim2.fromOffset(13, 12), 13, COLORS.Text)
label(antiCard, "مقاومة الاندفاع والدفع", UDim2.new(1, -120, 0, 25), UDim2.fromOffset(13, 40), 9, COLORS.Muted)

local antiEnabled = false

local antiButton = makeButton(antiCard, "تشغيل", UDim2.fromOffset(86, 36), UDim2.new(1, -98, 0.5, -18), COLORS.Green)

-- بطاقة مضاد الكلبشات (HD ;re)
local cuffCard = new("Frame", {
    Name = "AntiCuffCard",
    Size = UDim2.new(1, -24, 0, 112),
    Position = UDim2.fromOffset(12, 198),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, antiScroll)

round(cuffCard, 12)
outline(cuffCard, COLORS.Border)

new("Frame", {
    Size = UDim2.fromOffset(3, 75),
    Position = UDim2.fromOffset(0, 18),
    BackgroundColor3 = COLORS.Blue,
    BorderSizePixel = 0,
}, cuffCard)

label(cuffCard, "مضاد الكلبشات", UDim2.new(1, -120, 0, 25), UDim2.fromOffset(13, 12), 13, COLORS.Text)
label(cuffCard, "تنفيذ ;re عبر HD عند التقييد", UDim2.new(1, -120, 0, 25), UDim2.fromOffset(13, 40), 9, COLORS.Muted)

local cuffEnabled = false
local cuffButton = makeButton(cuffCard, "تشغيل", UDim2.fromOffset(86, 36), UDim2.new(1, -98, 0.5, -18), COLORS.Green)

local antiStatusCard = new("Frame", {
    Size = UDim2.new(1, -24, 0, 118),
    Position = UDim2.fromOffset(12, 319),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, antiScroll)

round(antiStatusCard, 11)
outline(antiStatusCard, COLORS.Border)

label(antiStatusCard, "PROTECTION STATUS", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 8), 9, COLORS.Muted)

local antiStatus = label(antiStatusCard, "مضاد السوط: متوقف", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 30), 11, COLORS.Red)

local speedLabel = label(antiStatusCard, "مقاومة الدفع: غير مفعّلة", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 56), 10, COLORS.Text)

local cuffStatusLabel = label(antiStatusCard, "مضاد الكلبشات: متوقف", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 80), 10, COLORS.Muted)

new("Frame", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.fromOffset(0, 437),
    BackgroundTransparency = 1,
}, antiScroll)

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

    antiStatus.Text = "مضاد السوط: متوقف"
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

    antiStatus.Text = "مضاد السوط: يعمل"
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

        -- الحركة الطبيعية المطلوبة
        local expectedVelocity = humanoid.MoveDirection * humanoid.WalkSpeed

        -- مقاومة الاندفاع الأفقي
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

        -- مقاومة دوران الشخصية الزائد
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
-- ANTI-CUFF (HD ;re)
--==================================================

local cuffConnections = {}
local cuffCooldown = false
local safeCFrame = nil

local function clearCuffConnections()
    for _, conn in ipairs(cuffConnections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(cuffConnections)
end

local function findHDRemote()
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        local n = obj.Name:lower()
        if (obj:IsA("RemoteFunction") or obj:IsA("RemoteEvent"))
            and (n:find("requestcommand") or n:find("hdadmin") or n:find("command") or n:find("cmd")) then
            return obj
        end
    end
    return nil
end

local function sendHDCommand(cmdText)
    local remote = findHDRemote()
    if remote then
        if remote:IsA("RemoteFunction") then
            local ok = pcall(function()
                remote:InvokeServer(cmdText)
            end)
            if ok then return true end
        elseif remote:IsA("RemoteEvent") then
            local ok = pcall(function()
                remote:FireServer(cmdText)
            end)
            if ok then return true end
        end
    end

    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        local channels = TextChatService:FindFirstChild("TextChannels")
        local rbxGeneral = channels and channels:FindFirstChild("RBXGeneral")
        if rbxGeneral and rbxGeneral:IsA("TextChannel") then
            local ok = pcall(function()
                rbxGeneral:SendAsync(cmdText)
            end)
            if ok then return true end
        end
    end

    return false
end

local function isCharacterCuffed(character)
    if not character then return false end

    for _, desc in ipairs(character:GetDescendants()) do
        local lname = desc.Name:lower()
        if lname:find("handcuff") or lname:find("cuff") or lname:find("arrest") then
            return true
        end

        if desc:IsA("WeldConstraint") then
            local p0, p1 = desc.Part0, desc.Part1
            if (p0 and p0.Parent and not p0:IsDescendantOf(character))
                or (p1 and p1.Parent and not p1:IsDescendantOf(character)) then
                return true
            end
        end
    end

    local cuffingFlag = character:FindFirstChild("Cuffing")
    if cuffingFlag and cuffingFlag:IsA("BoolValue") and cuffingFlag.Value == true then
        return true
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.PlatformStand then
        return true
    end

    for _, partName in ipairs({ "UpperTorso", "LowerTorso", "HumanoidRootPart", "Torso" }) do
        local part = character:FindFirstChild(partName)
        if part and part:IsA("BasePart") and part.Anchored then
            return true
        end
    end

    return false
end

local function triggerCuffRecover(character)
    if not cuffEnabled or cuffCooldown then return end
    cuffCooldown = true

    local savedCF = safeCFrame
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not savedCF and root then
        savedCF = root.CFrame
    end

    cuffStatusLabel.Text = "مضاد الكلبشات: إرسال ;re..."
    cuffStatusLabel.TextColor3 = COLORS.Blue

    sendHDCommand(";re me")

    task.spawn(function()
        local newChar = player.CharacterAdded:Wait()
        local newRoot = newChar:WaitForChild("HumanoidRootPart", 8)
        local newHum = newChar:WaitForChild("Humanoid", 8)

        if newRoot and newHum and savedCF then
            local deadline = tick() + 5
            repeat
                task.wait(0.05)
            until newHum.Health > 0 or tick() >= deadline

            task.wait(0.2)
            pcall(function()
                newRoot.CFrame = savedCF
            end)
        end

        cuffStatusLabel.Text = "مضاد الكلبشات: نشط (تم الاسترداد)"
        cuffStatusLabel.TextColor3 = COLORS.Green

        task.wait(1.5)
        cuffCooldown = false
    end)
end

local function hookCuffCharacter(character)
    clearCuffConnections()
    if not cuffEnabled or not character then return end

    local humanoid = character:WaitForChild("Humanoid", 5)
    local root = character:WaitForChild("HumanoidRootPart", 5)
    if not humanoid or not root then return end

    safeCFrame = root.CFrame

    table.insert(cuffConnections, character.DescendantAdded:Connect(function(desc)
        if not cuffEnabled or cuffCooldown then return end
        local lname = desc.Name:lower()
        if lname:find("handcuff") or lname:find("cuff") or lname:find("arrest") then
            triggerCuffRecover(character)
            return
        end

        if desc:IsA("WeldConstraint") then
            task.defer(function()
                if not cuffEnabled or cuffCooldown then return end
                local p0, p1 = desc.Part0, desc.Part1
                if (p0 and p0.Parent and not p0:IsDescendantOf(character))
                    or (p1 and p1.Parent and not p1:IsDescendantOf(character)) then
                    triggerCuffRecover(character)
                end
            end)
        end
    end))

    table.insert(cuffConnections, humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if not cuffEnabled or cuffCooldown then return end
        if humanoid.WalkSpeed == 0 then
            task.delay(0.25, function()
                if cuffEnabled and not cuffCooldown and humanoid.WalkSpeed == 0 then
                    triggerCuffRecover(character)
                end
            end)
        end
    end))

    table.insert(cuffConnections, RunService.Heartbeat:Connect(function()
        if not cuffEnabled or cuffCooldown then return end
        if not character.Parent or humanoid.Health <= 0 then return end

        local state = humanoid:GetState()
        local safeState = (
            state == Enum.HumanoidStateType.Running
            or state == Enum.HumanoidStateType.Landed
            or state == Enum.HumanoidStateType.Jumping
            or state == Enum.HumanoidStateType.Freefall
        )

        if safeState and not isCharacterCuffed(character) and root.Parent == character then
            safeCFrame = root.CFrame
        elseif isCharacterCuffed(character) then
            triggerCuffRecover(character)
        end
    end))
end

local function stopAntiCuff()
    cuffEnabled = false
    cuffCooldown = false
    clearCuffConnections()

    cuffButton.Text = "تشغيل"
    cuffButton.BackgroundColor3 = COLORS.Green

    cuffStatusLabel.Text = "مضاد الكلبشات: متوقف"
    cuffStatusLabel.TextColor3 = COLORS.Muted
end

local function startAntiCuff()
    stopAntiCuff()
    cuffEnabled = true

    cuffButton.Text = "إيقاف"
    cuffButton.BackgroundColor3 = COLORS.Red

    cuffStatusLabel.Text = "مضاد الكلبشات: نشط"
    cuffStatusLabel.TextColor3 = COLORS.Green

    if player.Character then
        task.spawn(function()
            hookCuffCharacter(player.Character)
        end)
    end
end

cuffButton.Activated:Connect(function()
    if cuffEnabled then
        stopAntiCuff()
    else
        startAntiCuff()
    end
end)

--==================================================
-- RESPAWN HANDLING
--==================================================

player.CharacterAdded:Connect(function(newCharacter)
    if antiEnabled then
        task.wait(1)

        if antiEnabled then
            startAntiWhip()
        end
    end

    if cuffEnabled then
        task.spawn(function()
            hookCuffCharacter(newCharacter)
        end)
    end
end)

--==================================================
-- DRAGGABLE TOGGLE BUTTON
--==================================================

local toggleBtn = makeButton(gui, "✕", UDim2.fromOffset(44, 44), UDim2.new(0, 14, 0.5, -22), COLORS.Accent)

toggleBtn.Name = "ToggleButton"
toggleBtn.TextSize = 18
toggleBtn.ZIndex = 10
toggleBtn.Active = true

round(toggleBtn, 13)
outline(toggleBtn, COLORS.Border)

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

    newX = math.clamp(newX, 0, viewport.X - toggleBtn.AbsoluteSize.X)
    newY = math.clamp(newY, 0, viewport.Y - toggleBtn.AbsoluteSize.Y)

    toggleBtn.Position = UDim2.fromOffset(newX, newY)
end)

local function toggleWindow()
    window.Visible = not window.Visible

    if window.Visible then
        toggleBtn.Text = "✕"
        toggleBtn.BackgroundColor3 = COLORS.Accent
    else
        toggleBtn.Text = "☰"
        toggleBtn.BackgroundColor3 = COLORS.Green
    end
end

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
print("MILLER PANEL V2 LOADED")
print("Developer: Miller")
print("Status: Script Under Testing")
print("====================================")
