-- PveScript v5 | Combat (Aim + FOV) + Team Check
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Удаляем старое
for _, name in ipairs({"PveScriptGui", "PveScriptDraw"}) do
    local old = CoreGui:FindFirstChild(name)
    if old then old:Destroy() end
end

-- ================== ОСНОВНОЕ ОКНО ==================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PveScriptGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 320, 0, 280)
Frame.Position = UDim2.new(0.5, -160, 0.5, -140)
Frame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.ClipsDescendants = true
Frame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Frame

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(55, 55, 70)
Stroke.Thickness = 1.5
Stroke.Parent = Frame

-- Шапка
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
TopBar.BackgroundTransparency = 0.15
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.Parent = Frame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent = TopBar

local Accent = Instance.new("Frame")
Accent.Size = UDim2.new(1, -24, 0, 2)
Accent.Position = UDim2.new(0, 12, 1, -1)
Accent.BackgroundColor3 = Color3.fromRGB(90, 130, 255)
Accent.BorderSizePixel = 0
Accent.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "PveScript"
Title.TextColor3 = Color3.fromRGB(235, 235, 245)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -64, 0.5, -14)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(200, 200, 215)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.AutoButtonColor = false
MinBtn.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -32, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 110, 110)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

-- ================== БОКОВАЯ ПАНЕЛЬ ==================
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 84, 1, -54)
Sidebar.Position = UDim2.new(0, 8, 0, 46)
Sidebar.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Frame

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 8)
SidebarCorner.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -100, 1, -54)
Content.Position = UDim2.new(0, 92, 0, 46)
Content.BackgroundTransparency = 1
Content.ClipsDescendants = true
Content.Parent = Frame

-- Водяной знак
local Watermark = Instance.new("TextLabel")
Watermark.Size = UDim2.new(1, 0, 0, 30)
Watermark.Position = UDim2.new(0, 14, 1, -34)
Watermark.BackgroundTransparency = 1
Watermark.Text = "PveScript"
Watermark.TextColor3 = Color3.fromRGB(120, 120, 135)
Watermark.TextTransparency = 0.65
Watermark.Font = Enum.Font.GothamBold
Watermark.TextSize = 13
Watermark.TextXAlignment = Enum.TextXAlignment.Left
Watermark.ZIndex = 1
Watermark.Parent = Frame

-- ================== ВКЛАДКИ ==================
local pages = {}
local tabButtons = {}
local activeTab = nil

local function selectTab(name)
    if activeTab == name then return end
    activeTab = name
    for tabName, page in pairs(pages) do
        page.Visible = (tabName == name)
    end
    for tabName, btn in pairs(tabButtons) do
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = (tabName == name) and Color3.fromRGB(70, 130, 255) or Color3.fromRGB(35, 35, 46)
        }):Play()
        btn.TextColor3 = (tabName == name) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 205)
    end
end

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -12, 0, 32)
    btn.Position = UDim2.new(0, 6, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 46)
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(190, 190, 205)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = Sidebar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    tabButtons[name] = btn

    local page = Instance.new("Frame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = Content

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Padding = UDim.new(0, 6)
    pageLayout.Parent = page

    pages[name] = page
    return page
end

-- ================== ЭЛЕМЕНТЫ УПРАВЛЕНИЯ ==================
local function makeToggle(parent, text, layoutOrder)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 30)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 35, 46)
    Btn.BorderSizePixel = 0
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.LayoutOrder = layoutOrder
    Btn.Parent = parent

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 8)
    BtnCorner.Parent = Btn

    local BtnStroke = Instance.new("UIStroke")
    BtnStroke.Color = Color3.fromRGB(55, 55, 70)
    BtnStroke.Thickness = 1
    BtnStroke.Parent = Btn

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(220, 220, 235)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Btn

    local Switch = Instance.new("Frame")
    Switch.Size = UDim2.new(0, 36, 0, 18)
    Switch.Position = UDim2.new(1, -46, 0.5, -9)
    Switch.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    Switch.BorderSizePixel = 0
    Switch.Parent = Btn

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(0, 9)
    SwitchCorner.Parent = Switch

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 14, 0, 14)
    Knob.Position = UDim2.new(0, 2, 0.5, -7)
    Knob.BackgroundColor3 = Color3.fromRGB(200, 200, 215)
    Knob.BorderSizePixel = 0
    Knob.Parent = Switch

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(0, 7)
    KnobCorner.Parent = Knob

    local state = false

    Btn.MouseEnter:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(42, 42, 56)}):Play()
    end)
    Btn.MouseLeave:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(35, 35, 46)}):Play()
    end)

    Btn.MouseButton1Click:Connect(function()
        state = not state
        if state then
            TweenService:Create(Switch, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(70, 130, 255)}):Play()
            TweenService:Create(Knob, TweenInfo.new(0.2), {Position = UDim2.new(1, -16, 0.5, -7)}):Play()
            BtnStroke.Color = Color3.fromRGB(70, 130, 255)
        else
            TweenService:Create(Switch, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(50, 50, 65)}):Play()
            TweenService:Create(Knob, TweenInfo.new(0.2), {Position = UDim2.new(0, 2, 0.5, -7)}):Play()
            BtnStroke.Color = Color3.fromRGB(55, 55, 70)
        end
    end)

    return Btn, function() return state end
end

local function makeCycler(parent, textPrefix, values, defaultIndex, layoutOrder, onChange)
    local index = defaultIndex or 1
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 30)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 35, 46)
    Btn.BorderSizePixel = 0
    Btn.Text = textPrefix .. tostring(values[index])
    Btn.TextColor3 = Color3.fromRGB(220, 220, 235)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 12
    Btn.AutoButtonColor = false
    Btn.LayoutOrder = layoutOrder
    Btn.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = Btn
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(55, 55, 70)
    s.Thickness = 1
    s.Parent = Btn

    Btn.MouseButton1Click:Connect(function()
        index = index + 1
        if index > #values then index = 1 end
        Btn.Text = textPrefix .. tostring(values[index])
        if onChange then onChange(values[index], index) end
    end)

    if onChange then onChange(values[index], index) end
    return Btn, function() return values[index], index end
end

-- ================== РАЗДЕЛЫ ==================
-- 1. Визуал
local visualPage = createTab("Визуал")
local _, getESP = makeToggle(visualPage, "ESP", 1)
local _, getHL = makeToggle(visualPage, "Подсветка", 2)

-- 2. Combat
local combatPage = createTab("Combat")
local _, getAim = makeToggle(combatPage, "Aim", 1)
local _, getTeamCheck = makeToggle(combatPage, "Команды", 2)

-- FOV настройки
local fovValues = {160, 360, 600}
local fovValue = 160
local fovColorList = {
    {name = "Красный", color = Color3.fromRGB(255, 60, 60)},
    {name = "Зелёный", color = Color3.fromRGB(60, 255, 100)},
    {name = "Синий", color = Color3.fromRGB(60, 140, 255)},
    {name = "Жёлтый", color = Color3.fromRGB(255, 230, 60)},
    {name = "Фиолетовый", color = Color3.fromRGB(180, 80, 255)},
    {name = "Голубой", color = Color3.fromRGB(60, 230, 255)},
    {name = "Оранжевый", color = Color3.fromRGB(255, 150, 50)},
    {name = "Розовый", color = Color3.fromRGB(255, 100, 200)},
    {name = "Белый", color = Color3.fromRGB(255, 255, 255)},
    {name = "Бирюзовый", color = Color3.fromRGB(60, 255, 200)}
}
local fovColorIndex = 1
local targetParts = {"Голова", "Шея", "Живот", "Ноги"}
local targetPartIndex = 1

makeCycler(combatPage, "FOV: ", fovValues, 1, 3, function(val) fovValue = val end)
makeCycler(combatPage, "Цвет: ", (function()
    local t = {}
    for _, c in ipairs(fovColorList) do table.insert(t, c.name) end
    return t
end)(), 1, 4, function(_, idx) fovColorIndex = idx end)
makeCycler(combatPage, "Часть: ", targetParts, 1, 5, function(_, idx) targetPartIndex = idx end)

-- Активируем первую вкладку
selectTab("Визуал")

-- ================== РИСОВАЛКА ESP И FOV ==================
local drawGui = Instance.new("ScreenGui")
drawGui.Name = "PveScriptDraw"
drawGui.ResetOnSpawn = false
drawGui.Parent = CoreGui

local function makeLine(color, thickness)
    local ok, d = pcall(function()
        local line = Drawing.new("Line")
        line.Color = color
        line.Thickness = thickness
        line.Transparency = 1
        line.Visible = false
        return line
    end)
    if ok and d then
        return {type = "drawing", obj = d,
            setVisible = function(v) d.Visible = v end,
            setFromTo = function(from, to) d.From = from; d.To = to end,
            setColor = function(c) d.Color = c end}
    end
    local f = Instance.new("Frame")
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.Visible = false
    f.Parent = drawGui
    return {type = "frame", obj = f,
        setVisible = function(v) f.Visible = v end,
        setFromTo = function(from, to)
            local delta = to - from
            local length = delta.Magnitude
            local center = (from + to) / 2
            f.Size = UDim2.new(0, length, 0, thickness)
            f.Position = UDim2.new(0, center.X - length/2, 0, center.Y - thickness/2)
            f.Rotation = math.deg(math.atan2(delta.Y, delta.X))
        end,
        setColor = function(c) f.BackgroundColor3 = c end}
end

local espLines = {}

-- FOV круг (сделаем через 24 линии-сегмента или один Frame-круг)
local fovCircle = Instance.new("Frame")
fovCircle.Name = "FOV_Circle"
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = drawGui
local fovCircleCorner = Instance.new("UICorner")
fovCircleCorner.CornerRadius = UDim.new(1, 0)
fovCircleCorner.Parent = fovCircle
local fovCircleStroke = Instance.new("UIStroke")
fovCircleStroke.Thickness = 2
fovCircleStroke.Color = Color3.fromRGB(255, 60, 60)
fovCircleStroke.Parent = fovCircle

-- ================== HIGHLIGHT ==================
local highlights = {}

local function getTeamColor(plr)
    if getTeamCheck() then
        local myTeam = LocalPlayer.Team
        if plr.Team and myTeam then
            if plr.Team == myTeam then
                return Color3.fromRGB(0, 255, 0) -- союзник зелёный
            end
        end
    end
    return Color3.fromRGB(255, 0, 0) -- враг красный
end

local function createHighlight(plr)
    local char = plr.Character
    if not char then return end
    local hl = Instance.new("Highlight")
    hl.Name = "PveScriptHL"
    hl.FillColor = getTeamColor(plr)
    hl.OutlineColor = getTeamColor(plr)
    hl.FillTransparency = 0.4
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = char
    hl.Parent = CoreGui
    highlights[plr] = hl
end

local function updateHighlights(enabled)
    if enabled then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and not highlights[plr] then
                createHighlight(plr)
            end
        end
    else
        for plr, hl in pairs(highlights) do
            hl:Destroy()
            highlights[plr] = nil
        end
    end
end

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        if getHL() then
            task.wait(0.2)
            if getHL() and not highlights[plr] then
                createHighlight(plr)
            end
        end
    end)
end)

Players.PlayerRemoving:Connect(function(plr)
    if highlights[plr] then
        highlights[plr]:Destroy()
        highlights[plr] = nil
    end
end)

-- ================== AIM ЛОГИКА ==================
local function getTargetPart(plr)
    local char = plr.Character
    if not char then return nil end
    local partName = targetParts[targetPartIndex]
    if partName == "Голова" then return char:FindFirstChild("Head")
    elseif partName == "Шея" then return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    elseif partName == "Живот" then return char:FindFirstChild("LowerTorso")
    elseif partName == "Ноги" then return char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("RightUpperLeg")
    end
end

local function isEnemy(plr)
    if not getTeamCheck() then return true end
    local myTeam = LocalPlayer.Team
    if myTeam and plr.Team then
        return plr.Team ~= myTeam
    end
    return true -- если нет команды, считаем врагом
end

-- ================== ОБНОВЛЕНИЕ В КАЖДОМ КАДРЕ ==================
RunService.RenderStepped:Connect(function()
    local viewport = Camera.ViewportSize
    local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
    local topCenter = Vector2.new(viewport.X / 2, 0)

    -- FOV круг
    if getAim() then
        local radius = fovValue / 2
        fovCircle.Size = UDim2.new(0, radius * 2, 0, radius * 2)
        fovCircle.Position = UDim2.new(0.5, -radius, 0.5, -radius)
        fovCircleStroke.Color = fovColorList[fovColorIndex].color
        fovCircle.Visible = true
    else
        fovCircle.Visible = false
    end

    -- ESP линии
    if getESP() then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                    if onScreen and screenPos.Z > 0 then
                        if not espLines[plr] then
                            espLines[plr] = makeLine(Color3.fromRGB(255, 80, 80), 2)
                        end
                        local line = espLines[plr]
                        line.setFromTo(topCenter, Vector2.new(screenPos.X, screenPos.Y))
                        line.setVisible(true)
                    else
                        if espLines[plr] then espLines[plr].setVisible(false) end
                    end
                end
            end
        end
    else
        for _, line in pairs(espLines) do
            line.setVisible(false)
        end
    end

    -- Aim
    if getAim() then
        local bestTarget = nil
        local bestDist = fovValue
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and isEnemy(plr) then
                local part = getTargetPart(plr)
                if part then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen and screenPos.Z > 0 then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            bestTarget = part
                        end
                    end
                end
            end
        end
        if bestTarget then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, bestTarget.Position)
        end
    end
end)

-- Обновление подсветки
local lastHLState = false
RunService.Heartbeat:Connect(function()
    local current = getHL()
    if current ~= lastHLState then
        lastHLState = current
        updateHighlights(current)
    end
    -- Если команды включены, перекрашиваем существующие подсветки
    if getHL() and getTeamCheck() then
        for plr, hl in pairs(highlights) do
            local c = getTeamColor(plr)
            if hl.FillColor ~= c then
                hl.FillColor = c
                hl.OutlineColor = c
            end
        end
    end
end)

-- ================== ПЕРЕТАСКИВАНИЕ ==================
local minimized = false
local dragging = false
local dragStart, startPos

local function startDrag(input)
    if not minimized then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Frame.Position
    end
end

TopBar.InputBegan:Connect(startDrag)
Frame.InputBegan:Connect(startDrag)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Frame.Position = UDim2.new(startPos.X.Scale, startPos.
        -- ================== ПЕРЕТАСКИВАНИЕ ==================
local minimized = false
local dragging = false
local dragStart, startPos

local function startDrag(input)
    if not minimized then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Frame.Position
    end
end

TopBar.InputBegan:Connect(startDrag)
Frame.InputBegan:Connect(startDrag)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Свернуть / развернуть
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Sidebar.Visible = false
        Content.Visible = false
        Watermark.Visible = false
        Frame.Size = UDim2.new(0, 320, 0, 40)
        MinBtn.Text = "+"
    else
        Sidebar.Visible = true
        Content.Visible = true
        Watermark.Visible = true
        Frame.Size = UDim2.new(0, 320, 0, 280)
        MinBtn.Text = "—"
    end
end)

-- Закрыть (скрыть)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
end)

-- Возврат по RightShift (если есть клавиатура)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        ScreenGui.Enabled = not ScreenGui.Enabled
    end
end)

print("✅ PveScript v5 (Combat: Aim/FOV/TeamCheck) загружен")
