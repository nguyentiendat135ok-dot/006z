--[[
    MENU 006 HUB - BLOX FRUITS v7 (SILENT AIM + SMOOTH FLY + FIX LAG THẬT)
    - Menu nhỏ gọn 420x400
    - Fly mượt (BodyVelocity P-controller, không giật)
    - Aim: silent aim khi bấm chuột trái / dùng skill → tự xoay camera tới địch
    - Fix lag: tắt Lighting effects + Terrain waves + Particles (loại trừ nhân vật)
]]

-- ============ SERVICES ============
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============ ANTI-DETECT ============
pcall(function()
    if hookmetamethod and getnamecallmethod then
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            if getnamecallmethod() == "Kick" then return end
            return old(self, ...)
        end)
    end
end)
pcall(function()
    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- ============ CONFIG ============
local Config = {
    aim = false, aimFov = 300,
    espPlayer = false, espFruit = false, espChest = false,
    fastAttack = false, turboAttack = false,
    autoFarm = false, gatherMobs = false, autoQuest = false,
    turboFarm = false, farmRange = 300, attackSpeed = 80,
    flyHigh = false, flyHeight = 80, walkLava = false,
    farmChest = false, chestTimeout = 1000,
    autoFruit = false, xray = false,
    perfMenu = false, lagLevel = 0,
}

local blurEffect = Instance.new("BlurEffect")
blurEffect.Size = 0
blurEffect.Parent = Lighting

-- ============ PROTECT ============
local function protectGui(gui)
    if syn and syn.protect_gui then pcall(syn.protect_gui, gui)
    elseif protectgui then pcall(protectgui, gui)
    elseif gethui then pcall(function() gui.Parent = gethui() end) end
end
pcall(function()
    local ex = CoreGui:FindFirstChild("Sakura_006_Hub") or (gethui and gethui():FindFirstChild("Sakura_006_Hub"))
    if ex then ex:Destroy() end
    local exL = CoreGui:FindFirstChild("006Hub_Loading")
    if exL then exL:Destroy() end
end)

-- ============ LOADING ============
local LoadingGui = Instance.new("ScreenGui")
LoadingGui.Name = "006Hub_Loading"
LoadingGui.ResetOnSpawn = false
LoadingGui.IgnoreGuiInset = true
LoadingGui.DisplayOrder = 9999999
protectGui(LoadingGui)
if not LoadingGui.Parent then LoadingGui.Parent = CoreGui end

local LoadBg = Instance.new("Frame")
LoadBg.Size = UDim2.new(1, 0, 1, 0)
LoadBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
LoadBg.BorderSizePixel = 0
LoadBg.Parent = LoadingGui

local LoadLogo = Instance.new("TextLabel")
LoadLogo.Size = UDim2.new(1, 0, 0, 40)
LoadLogo.Position = UDim2.new(0, 0, 0.5, -80)
LoadLogo.BackgroundTransparency = 1
LoadLogo.Text = "⚔ 006 HUB ⚔"
LoadLogo.TextColor3 = Color3.fromRGB(255, 105, 180)
LoadLogo.TextSize = 28
LoadLogo.Font = Enum.Font.GothamBold
LoadLogo.Parent = LoadBg

local LoadText = Instance.new("TextLabel")
LoadText.Size = UDim2.new(1, 0, 0, 25)
LoadText.Position = UDim2.new(0, 0, 0.5, -25)
LoadText.BackgroundTransparency = 1
LoadText.Text = "LOADING MENU..."
LoadText.TextColor3 = Color3.fromRGB(255, 182, 193)
LoadText.TextSize = 16
LoadText.Font = Enum.Font.Gotham
LoadText.Parent = LoadBg

local LoadBarBg = Instance.new("Frame")
LoadBarBg.Size = UDim2.new(0, 320, 0, 4)
LoadBarBg.Position = UDim2.new(0.5, -160, 0.5, 20)
LoadBarBg.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
LoadBarBg.BackgroundTransparency = 0.85
LoadBarBg.BorderSizePixel = 0
LoadBarBg.Parent = LoadBg
Instance.new("UICorner", LoadBarBg).CornerRadius = UDim.new(1, 0)

local LoadBar = Instance.new("Frame")
LoadBar.Size = UDim2.new(0, 0, 1, 0)
LoadBar.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
LoadBar.BorderSizePixel = 0
LoadBar.Parent = LoadBarBg
Instance.new("UICorner", LoadBar).CornerRadius = UDim.new(1, 0)

local LoadPercent = Instance.new("TextLabel")
LoadPercent.Size = UDim2.new(1, 0, 0, 20)
LoadPercent.Position = UDim2.new(0, 0, 0.5, 40)
LoadPercent.BackgroundTransparency = 1
LoadPercent.Text = "0%"
LoadPercent.TextColor3 = Color3.fromRGB(255, 105, 180)
LoadPercent.TextSize = 15
LoadPercent.Font = Enum.Font.GothamBold
LoadPercent.Parent = LoadBg

task.spawn(function()
    local prog = 0
    while prog < 100 do
        prog = math.min(100, prog + math.random(5, 12))
        pcall(function() TweenService:Create(LoadBar, TweenInfo.new(0.1), {Size = UDim2.new(prog / 100, 0, 1, 0)}):Play() end)
        LoadPercent.Text = tostring(math.floor(prog)) .. "%"
        task.wait(0.06)
    end
    task.wait(0.35)
    pcall(function()
        TweenService:Create(LoadBg, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
        TweenService:Create(LoadLogo, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
        TweenService:Create(LoadText, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
        TweenService:Create(LoadBarBg, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
        TweenService:Create(LoadBar, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
        TweenService:Create(LoadPercent, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
    end)
    task.wait(0.6)
    LoadingGui:Destroy()
end)

-- ============ SCREEN GUI ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Sakura_006_Hub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
protectGui(ScreenGui)
if not ScreenGui.Parent then ScreenGui.Parent = CoreGui end

-- ============ POV AIM ============
local useDrawing = pcall(function() return Drawing ~= nil end) and Drawing ~= nil
local povRing
if useDrawing then
    povRing = Drawing.new("Circle")
    povRing.Visible = false
    povRing.Thickness = 1
    povRing.Color = Color3.fromRGB(255, 60, 100)
    povRing.Transparency = 0.85
    povRing.Filled = false
    povRing.NumSides = 48
end
RunService.RenderStepped:Connect(function()
    if not (useDrawing and povRing) then return end
    if Config.aim then
        povRing.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        povRing.Radius = Config.aimFov / 2
        povRing.Visible = true
    else
        povRing.Visible = false
    end
end)

-- ============ AVATAR MẮT CÚ ============
local Avatar = Instance.new("TextButton")
Avatar.Name = "AvatarEagleEye"
Avatar.Size = UDim2.new(0, 48, 0, 48)
Avatar.Position = UDim2.new(0, 16, 0.5, -24)
Avatar.BackgroundColor3 = Color3.fromRGB(25, 0, 0)
Avatar.Text = ""
Avatar.AutoButtonColor = false
Avatar.BorderSizePixel = 0
Avatar.ZIndex = 10000
Avatar.Parent = ScreenGui
Instance.new("UICorner", Avatar).CornerRadius = UDim.new(1, 0)

local avStroke = Instance.new("UIStroke", Avatar)
avStroke.Color = Color3.fromRGB(180, 0, 0)
avStroke.Thickness = 2
avStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local function makeEyeFrame(name, size, pos, color, z)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(size, 0, size, 0)
    f.Position = UDim2.new(pos, 0, pos, 0)
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.ZIndex = z
    f.Parent = Avatar
    Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
    return f
end
makeEyeFrame("Iris", 0.65, 0.175, Color3.fromRGB(200, 10, 10), 10001)
makeEyeFrame("DarkIris", 0.4, 0.3, Color3.fromRGB(120, 0, 0), 10002)
makeEyeFrame("Pupil", 0.25, 0.375, Color3.fromRGB(0, 0, 0), 10003)
makeEyeFrame("Glow", 0.12, 0.32, Color3.fromRGB(255, 180, 180), 10004)

task.spawn(function()
    while Avatar.Parent do
        if not Config.perfMenu then
            pcall(function() TweenService:Create(avStroke, TweenInfo.new(1, Enum.EasingStyle.Sine), {Thickness = 4, Color = Color3.fromRGB(255, 40, 40)}):Play() end)
            task.wait(1)
            if not Avatar.Parent then break end
            if not Config.perfMenu then
                pcall(function() TweenService:Create(avStroke, TweenInfo.new(1, Enum.EasingStyle.Sine), {Thickness = 2, Color = Color3.fromRGB(180, 0, 0)}):Play() end)
            end
            task.wait(1)
        else task.wait(1) end
    end
end)

-- ============ MAIN (NHỎ HƠN) ============
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 420, 0, 400)
Main.Position = UDim2.new(0.5, -210, 0.5, -200)
Main.BackgroundColor3 = Color3.fromRGB(15, 8, 25)
Main.BackgroundTransparency = 0.88
Main.BorderSizePixel = 0
Main.Visible = false
Main.ZIndex = 9998
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

local mainStroke = Instance.new("UIStroke", Main)
mainStroke.Color = Color3.fromRGB(255, 105, 180)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.6

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 20, 40)
TitleBar.BackgroundTransparency = 0.75
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 9999
TitleBar.Parent = Main
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -70, 1, 0)
TitleText.Position = UDim2.new(0, 12, 0, 0)
TitleText.Text = "⚔ MENU 006 HUB ⚔"
TitleText.TextColor3 = Color3.fromRGB(255, 105, 180)
TitleText.TextSize = 13
TitleText.Font = Enum.Font.GothamBold
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.BackgroundTransparency = 1
TitleText.ZIndex = 10000
TitleText.Parent = TitleBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 22, 0, 22)
minBtn.Position = UDim2.new(1, -52, 0, 7)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 70)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.ZIndex = 10001
minBtn.Parent = TitleBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 4)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 22, 0, 22)
closeBtn.Position = UDim2.new(1, -26, 0, 7)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 70)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.ZIndex = 10001
closeBtn.Parent = TitleBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -14, 1, -44)
Content.Position = UDim2.new(0, 7, 0, 42)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = Color3.fromRGB(255, 105, 180)
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.ZIndex = 9999
Content.Parent = Main
Instance.new("UIListLayout", Content).Padding = UDim.new(0, 5)

local clickOutside = Instance.new("TextButton")
clickOutside.Size = UDim2.new(1, 0, 1, 0)
clickOutside.BackgroundTransparency = 1
clickOutside.Text = ""
clickOutside.Visible = false
clickOutside.ZIndex = 9997
clickOutside.Parent = ScreenGui

-- ============ OPEN/CLOSE ============
local isOpen = false
local lastDragEnd = 0

local function openMenu()
    isOpen = true
    Content.Visible = true
    minBtn.Text = "-"
    Main.Visible = true
    Main.Size = UDim2.new(0, 420, 0, 0)
    Main.BackgroundTransparency = 1
    TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Back),
        {Size = UDim2.new(0, 420, 0, 400), BackgroundTransparency = Config.perfMenu and 0.05 or 0.88}):Play()
    clickOutside.Visible = true
    if not Config.perfMenu then
        pcall(function() TweenService:Create(blurEffect, TweenInfo.new(0.3), {Size = 8}):Play() end)
    end
end
local function closeMenu()
    isOpen = false
    TweenService:Create(Main, TweenInfo.new(0.25, Enum.EasingStyle.Quart),
        {Size = UDim2.new(0, 420, 0, 0), BackgroundTransparency = 1}):Play()
    task.delay(0.25, function() Main.Visible = false end)
    clickOutside.Visible = false
    pcall(function() TweenService:Create(blurEffect, TweenInfo.new(0.25), {Size = 0}):Play() end)
end
clickOutside.MouseButton1Click:Connect(function()
    if isOpen and (tick() - lastDragEnd) > 0.25 then closeMenu() end
end)
minBtn.MouseButton1Click:Connect(function()
    if Main.Size.Y.Offset > 80 then
        Content.Visible = false
        TweenService:Create(Main, TweenInfo.new(0.3), {Size = UDim2.new(0, 420, 0, 36)}):Play()
        minBtn.Text = "□"
    else
        Content.Visible = true
        TweenService:Create(Main, TweenInfo.new(0.3), {Size = UDim2.new(0, 420, 0, 400)}):Play()
        minBtn.Text = "-"
    end
end)
closeBtn.MouseButton1Click:Connect(closeMenu)

-- ============ DRAG AVATAR ============
local avDragging, avMoved = false, false
local avStartX, avStartY, avOrigX, avOrigY
Avatar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        avDragging = true; avMoved = false
        avStartX = input.Position.X; avStartY = input.Position.Y
        avOrigX = Avatar.AbsolutePosition.X; avOrigY = Avatar.AbsolutePosition.Y
        Avatar.Position = UDim2.new(0, avOrigX, 0, avOrigY)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if not avDragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local dx = input.Position.X - avStartX
        local dy = input.Position.Y - avStartY
        if math.abs(dx) > 4 or math.abs(dy) > 4 then avMoved = true end
        local vp = Camera.ViewportSize
        Avatar.Position = UDim2.new(0, math.max(0, math.min(vp.X - 48, avOrigX + dx)), 0, math.max(0, math.min(vp.Y - 48, avOrigY + dy)))
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if not avDragging then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        avDragging = false
        if not avMoved then
            if isOpen then closeMenu() else openMenu() end
        end
    end
end)

-- ============ DRAG MENU ============
local mDragging = false
local mStartX, mStartY, mOrigX, mOrigY
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if input.Target == minBtn or input.Target == closeBtn then return end
        mDragging = true
        mStartX = input.Position.X; mStartY = input.Position.Y
        mOrigX = Main.AbsolutePosition.X; mOrigY = Main.AbsolutePosition.Y
        Main.Position = UDim2.new(0, mOrigX, 0, mOrigY)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if mDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local vp = Camera.ViewportSize
        local maxX = math.max(0, vp.X - 420)
        local maxY = math.max(0, vp.Y - 36)
        local nx = math.max(0, math.min(maxX, mOrigX + input.Position.X - mStartX))
        local ny = math.max(0, math.min(maxY, mOrigY + input.Position.Y - mStartY))
        Main.Position = UDim2.new(0, nx, 0, ny)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if mDragging then
            mDragging = false
            lastDragEnd = tick()
        end
    end
end)

-- ============ COMPONENTS ============
local toggleRefs = {}

local function setToggleState(key, st)
    local r = toggleRefs[key]
    if not r then return end
    Config[key] = st
    if st then
        r.lbl.TextColor3 = Color3.fromRGB(255, 220, 235)
        r.status.Text = "ON"
        r.status.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
    else
        r.lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        r.status.Text = "OFF"
        r.status.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
    end
    if r.onChange then pcall(r.onChange, st) end
end

local function toggleRadio(key)
    local r = toggleRefs[key]
    if not r or not r.isRadio then return end
    local wasOn = Config[key]
    for k, other in pairs(toggleRefs) do
        if other.isRadio and other.groupKey == r.groupKey and k ~= key and Config[k] then
            Config[k] = false
            other.lbl.Text = "○ " .. other.baseName
            other.lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            other.status.Text = "OFF"
            other.status.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
            if other.onChange then pcall(other.onChange, false) end
        end
    end
    if wasOn then
        Config[key] = false
        r.lbl.Text = "○ " .. r.baseName
        r.lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        r.status.Text = "OFF"
        r.status.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
        if r.onChange then pcall(r.onChange, false) end
    else
        Config[key] = true
        r.lbl.Text = "● " .. r.baseName
        r.lbl.TextColor3 = Color3.fromRGB(255, 220, 235)
        r.status.Text = "ON"
        r.status.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
        if r.onChange then pcall(r.onChange, true) end
    end
end

local function makeSection(title, parent)
    local s = Instance.new("TextLabel")
    s.Size = UDim2.new(1, -8, 0, 20)
    s.BackgroundTransparency = 1
    s.Text = "━━ " .. title .. " ━━"
    s.TextColor3 = Color3.fromRGB(255, 105, 180)
    s.TextSize = 10
    s.Font = Enum.Font.GothamBold
    s.TextXAlignment = Enum.TextXAlignment.Left
    s.ZIndex = 10000
    s.Parent = parent or Content
end

local function makeToggle(name, key, onChange, parent, radioGroup)
    parent = parent or Content
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 28)
    btn.BackgroundColor3 = Color3.fromRGB(40, 25, 55)
    btn.BackgroundTransparency = 0.75
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 10000
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -58, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.Text = (radioGroup and "○ " or "") .. name
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.BackgroundTransparency = 1
    lbl.ZIndex = 10001
    lbl.Parent = btn

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(0, 40, 0, 18)
    status.Position = UDim2.new(1, -46, 0.5, -9)
    status.Text = "OFF"
    status.TextColor3 = Color3.fromRGB(200, 200, 200)
    status.TextSize = 9
    status.Font = Enum.Font.GothamBold
    status.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
    status.BackgroundTransparency = 0.3
    status.ZIndex = 10001
    status.Parent = btn
    Instance.new("UICorner", status).CornerRadius = UDim.new(0, 10)

    toggleRefs[key] = {
        btn = btn, lbl = lbl, status = status,
        onChange = onChange,
        isRadio = radioGroup ~= nil,
        groupKey = radioGroup,
        baseName = name
    }

    btn.MouseButton1Click:Connect(function()
        if radioGroup then toggleRadio(key)
        else setToggleState(key, not Config[key]) end
    end)
    return btn
end

local function makeSlider(name, key, min, max, default, onChange, parent)
    parent = parent or Content
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -8, 0, 34)
    frame.BackgroundColor3 = Color3.fromRGB(40, 25, 55)
    frame.BackgroundTransparency = 0.75
    frame.ZIndex = 10000
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 5)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 0, 15)
    lbl.Position = UDim2.new(0, 8, 0, 3)
    lbl.Text = name .. ": " .. default
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.BackgroundTransparency = 1
    lbl.ZIndex = 10001
    lbl.Parent = frame

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(1, -16, 0, 5)
    track.Position = UDim2.new(0, 8, 0, 22)
    track.BackgroundColor3 = Color3.fromRGB(80, 20, 80)
    track.Text = ""
    track.AutoButtonColor = false
    track.ZIndex = 10001
    track.Parent = frame

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp((default - min) / (max - min), 0, 1), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
    fill.BorderSizePixel = 0
    fill.ZIndex = 10002
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)

    Config[key] = default
    local dragging = false
    local function upd(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = math.floor(min + (max - min) * rel + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = name .. ": " .. val
        Config[key] = val
        if onChange then pcall(onChange, val) end
    end
    track.MouseButton1Down:Connect(function() dragging = true; upd(UserInputService:GetMouseLocation().X) end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            upd(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local FarmGroup = Instance.new("Frame")
FarmGroup.BackgroundTransparency = 1
FarmGroup.Size = UDim2.new(1, 0, 0, 0)
FarmGroup.Visible = false
FarmGroup.Parent = Content
Instance.new("UIListLayout", FarmGroup).Padding = UDim.new(0, 5)

local function setFarmVisible(vis)
    FarmGroup.Visible = vis
    if vis then
        FarmGroup.AutomaticSize = Enum.AutomaticSize.Y
        FarmGroup.Size = UDim2.new(1, 0, 0, 0)
    else
        FarmGroup.AutomaticSize = Enum.AutomaticSize.None
        FarmGroup.Size = UDim2.new(1, 0, 0, 0)
    end
end

-- ============ BUILD MENU ============
makeSection("⚔ COMBAT")
makeToggle("🎯 AIM (Auto khi bắn)", "aim")
makeSlider("🎯 AIM FOV", "aimFov", 100, 800, 300)
makeToggle("⚡ FAST ATTACK", "fastAttack", nil, nil, "attack")
makeToggle("🔥 TURBO ATTACK", "turboAttack", nil, nil, "attack")

makeSection("🌊 MOVEMENT")
makeToggle("🌋 ĐI TRÊN LAVA + NƯỚC", "walkLava")
makeToggle("🕊 BAY CAO (Fly)", "flyHigh")
makeSlider("🕊 FLY HEIGHT (Y)", "flyHeight", 20, 500, 80)

makeSection("🌾 FARM LEVEL")
makeToggle("🌾 AUTO FARM", "autoFarm", function(st)
    setFarmVisible(st)
    if st then
        setToggleState("gatherMobs", true)
        setToggleState("autoQuest", true)
        setToggleState("flyHigh", true)
        if not Config.fastAttack and not Config.turboAttack then
            setToggleState("fastAttack", true)
        end
    end
end)
makeToggle("🧲 GOM QUÁI", "gatherMobs", nil, FarmGroup)
makeToggle("📜 AUTO QUEST", "autoQuest", nil, FarmGroup)
makeToggle("⚡ TURBO FARM", "turboFarm", function(st)
    if st then
        if Config.fastAttack then setToggleState("fastAttack", false) end
        if not Config.turboAttack then setToggleState("turboAttack", true) end
    end
end, FarmGroup)
makeSlider("📏 FARM RANGE", "farmRange", 100, 1000, 300, nil, FarmGroup)
makeSlider("⚡ ATTACK SPEED (ms)", "attackSpeed", 10, 500, 80, nil, FarmGroup)

makeSection("📦 FARM RƯƠNG")
makeToggle("📦 AUTO FARM RƯƠNG", "farmChest")
makeToggle("💎 ESP RƯƠNG", "espChest")
makeSlider("⏱ CHEST TIMEOUT", "chestTimeout", 500, 3000, 1000)

makeSection("🍎 DEVIL FRUIT")
makeToggle("🍎 AUTO NHẶT FRUIT", "autoFruit")
makeToggle("👁 ESP DEVIL FRUIT", "espFruit")

makeSection("👁 ESP")
makeToggle("👁 ESP PLAYER", "espPlayer")
makeToggle("🧱 XUYÊN TƯỜNG", "xray")

makeSection("⚙ PERFORMANCE")
makeToggle("💨 FIX LAG MENU", "perfMenu", function(st)
    if st then
        blurEffect.Size = 0
        Main.BackgroundTransparency = 0.05
        TitleBar.BackgroundTransparency = 0.15
        mainStroke.Thickness = 1
        avStroke.Thickness = 1
        avStroke.Color = Color3.fromRGB(120, 0, 0)
    else
        if isOpen then blurEffect.Size = 8 end
        Main.BackgroundTransparency = 0.88
        TitleBar.BackgroundTransparency = 0.75
        mainStroke.Thickness = 1.5
        avStroke.Thickness = 2
        avStroke.Color = Color3.fromRGB(180, 0, 0)
    end
end)
makeToggle("🚀 FIX LAG 50%", "lag50", function(st) Config.lagLevel = st and 1 or 0 end, nil, "lag")
makeToggle("🚀 FIX LAG 70%", "lag70", function(st) Config.lagLevel = st and 2 or 0 end, nil, "lag")
makeToggle("🚀 FIX LAG 90%", "lag90", function(st) Config.lagLevel = st and 3 or 0 end, nil, "lag")

-- ============ SILENT AIM (Auto khi bắn) ============
local silentTarget = nil
local silentExpire = 0

local function findClosestEnemy()
    local closest, dist = nil, Config.aimFov
    local mousePos = UserInputService:GetMouseLocation()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChild("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local sp, on = Camera:WorldToScreenPoint(hrp.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
                    if d < dist then dist = d; closest = hrp end
                end
            end
        end
    end
    return closest
end

-- Hook: khi bấm chuột trái hoặc tool activate → snap camera tới địch 1 frame
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not Config.aim then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local target = findClosestEnemy()
        if target then
            silentTarget = target
            silentExpire = tick() + 0.15
            -- Snap camera ngay lập tức (1 frame)
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

-- Giữ camera hướng tới target trong 0.15s để skill/gun fire theo hướng địch
RunService.RenderStepped:Connect(function()
    if not Config.aim then return end
    if silentTarget and tick() < silentExpire then
        if silentTarget.Parent and silentTarget.Parent:FindFirstChild("Humanoid") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, silentTarget.Position)
        else
            silentTarget = nil
        end
    else
        silentTarget = nil
    end
end)

-- ============ ESP PLAYER ============
local espObjects = {}
local function removeESP(p)
    local d = espObjects[p]
    if d then
        pcall(function() if d.box then d.box:Destroy() end end)
        pcall(function() if d.billboard then d.billboard:Destroy() end end)
        espObjects[p] = nil
    end
end
local function createESP(p)
    if p == LocalPlayer or espObjects[p] or not p.Character then return end
    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local box = Instance.new("BoxHandleAdornment")
    box.Size = Vector3.new(4, 6, 4)
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Transparency = 0.5
    local tm = p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team
    box.Color3 = tm and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
    box.Adornee = hrp
    box.Parent = CoreGui
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 100, 0, 24)
    bb.StudsOffset = Vector3.new(0, 3.5, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = hrp
    bb.Parent = CoreGui
    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = tm and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50)
    txt.TextStrokeTransparency = 0
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 11
    txt.Parent = bb
    espObjects[p] = {box = box, txt = txt, billboard = bb}
end
Players.PlayerRemoving:Connect(removeESP)
task.spawn(function()
    while task.wait(0.5) do
        if Config.espPlayer then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    local hum = p.Character:FindFirstChild("Humanoid")
                    if hrp and hum then
                        if not espObjects[p] then createESP(p) end
                        local d = espObjects[p]
                        if d then
                            d.box.Adornee = hrp; d.box.Visible = true
                            d.billboard.Adornee = hrp; d.billboard.Enabled = true
                            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                local dt = (hrp.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                                d.txt.Text = string.format("[%dHP] [%dm]", math.floor(hum.Health), math.floor(dt))
                            end
                        end
                    end
                end
            end
        else
            for p in pairs(espObjects) do removeESP(p) end
        end
    end
end)

-- ============ ATTACK ============
local function attackOnce()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
        for _, d in pairs(tool:GetDescendants()) do
            if d:IsA("RemoteEvent") then
                pcall(function() d:FireServer() end)
            end
        end
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0.5, 0.5))
    end)
end

task.spawn(function()
    while task.wait() do
        if Config.turboAttack then attackOnce()
        elseif Config.fastAttack then
            attackOnce()
            task.wait(math.max(Config.attackSpeed / 1000, 0.01))
        elseif Config.autoFarm then
            attackOnce()
            task.wait(math.max(Config.attackSpeed / 1000, 0.01))
        else task.wait(0.1) end
    end
end)

-- ============ FLY MƯỢT (BodyVelocity P-controller) ============
local flyBV = nil
local function cleanupFly()
    if flyBV then
        pcall(function() flyBV:Destroy() end)
        flyBV = nil
    end
end

RunService.Heartbeat:Connect(function(dt)
    if Config.flyHigh and LocalPlayer.Character then
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            if not flyBV or not flyBV.Parent then
                cleanupFly()
                flyBV = Instance.new("BodyVelocity")
                flyBV.MaxForce = Vector3.new(0, math.huge, 0)  -- CHỈ Y
                flyBV.Velocity = Vector3.new(0, 0, 0)
                flyBV.Parent = hrp
            end
            local diffY = Config.flyHeight - hrp.Position.Y
            -- P-controller với giới hạn tốc độ để mượt
            local velY = math.clamp(diffY * 8, -80, 80)
            flyBV.Velocity = Vector3.new(0, velY, 0)
        end
    else
        if flyBV then cleanupFly() end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    cleanupFly()
end)

-- ============ WALK LAVA/WATER ============
task.spawn(function()
    while task.wait(0.15) do
        if not Config.walkLava then continue end
        local char = LocalPlayer.Character
        if not char then continue end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = {char}
        params.FilterType = Enum.RaycastFilterType.Exclude
        local result = Workspace:Raycast(hrp.Position, Vector3.new(0, -10, 0), params)
        if result then
            local n = result.Instance.Name:lower()
            if result.Material == Enum.Material.Water or result.Material == Enum.Material.CorrodedMetal
                or n:find("water") or n:find("lava") or n:find("ocean") or n:find("sea") then
                pcall(function() hrp.CFrame = CFrame.new(hrp.Position.X, result.Position.Y + 3, hrp.Position.Z) end)
            end
        end
    end
end)

-- ============ GET MOBS ============
local function getMobs()
    local mobs = {}
    local seen = {}
    local function add(m)
        if not m or seen[m] or not m:IsA("Model") then return end
        if Players:GetPlayerFromCharacter(m) then return end
        local hum = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChild("Humanoid")
        local hrp = m:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.Health > 0 then
            seen[m] = true
            table.insert(mobs, m)
        end
    end
    local enemies = Workspace:FindFirstChild("Enemies") or Workspace:FindFirstChild("Mobs") or Workspace:FindFirstChild("NPCs")
    if enemies then
        for _, m in ipairs(enemies:GetChildren()) do add(m) end
    end
    if #mobs == 0 then
        for _, m in ipairs(Workspace:GetChildren()) do add(m) end
    end
    return mobs
end

-- ============ GOM QUÁI ============
task.spawn(function()
    while task.wait(0.3) do
        if Config.gatherMobs and LocalPlayer.Character then
            local myHrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myHrp then
                local myPos = myHrp.Position
                local cnt = 0
                for _, mob in ipairs(getMobs()) do
                    local hrp = mob:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local dist = (hrp.Position - myPos).Magnitude
                        if dist < Config.farmRange and dist > 8 and cnt < 20 then
                            pcall(function() hrp.CFrame = CFrame.new(myPos + Vector3.new(math.random(-5,5), 0, math.random(-5,5))) end)
                            cnt = cnt + 1
                        end
                    end
                end
            end
        end
    end
end)

-- ============ AUTO QUEST ============
task.spawn(function()
    while task.wait(3) do
        if Config.autoQuest and LocalPlayer.Character then
            pcall(function()
                local main = LocalPlayer.PlayerGui:FindFirstChild("Main")
                if main then
                    local quest = main:FindFirstChild("Quest")
                    if quest and quest:FindFirstChild("Quest") then
                        local startBtn = quest.Quest:FindFirstChild("Start")
                        if startBtn and startBtn:IsA("TextButton") then startBtn:Activate() end
                    end
                end
            end)
        end
    end
end)

-- ============ AUTO FARM TELEPORT ============
task.spawn(function()
    while task.wait(0.25) do
        if Config.autoFarm and LocalPlayer.Character then
            local myHrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myHrp then
                local myPos = myHrp.Position
                local nearestMob, ndist = nil, math.huge
                for _, mob in ipairs(getMobs()) do
                    local hrp = mob:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local dist = (hrp.Position - myPos).Magnitude
                        if dist < Config.farmRange and dist < ndist then
                            nearestMob = hrp; ndist = dist
                        end
                    end
                end
                if nearestMob then
                    pcall(function() myHrp.CFrame = CFrame.new(nearestMob.Position + Vector3.new(0, 5, 0)) end)
                end
            end
        end
    end
end)

-- ============ CHEST ============
local function getAllChests()
    local chests = {}
    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHrp then return chests end
    local myPos = myHrp.Position
    local seen = {}
    local function add(obj)
        if seen[obj] then return end
        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
        if not part then
            part = obj:FindFirstChild("Hitbox") or obj:FindFirstChild("Chest")
            if part and not part:IsA("BasePart") then part = nil end
        end
        if part then
            seen[obj] = true
            table.insert(chests, {obj = obj, part = part, dist = (part.Position - myPos).Magnitude})
        end
    end
    for _, fn in ipairs({"Chests", "Chest", "chests", "Treasure", "Treasures", "treasures"}) do
        local f = Workspace:FindFirstChild(fn)
        if f then
            for _, c in ipairs(f:GetChildren()) do add(c) end
            if #chests > 0 then
                table.sort(chests, function(a, b) return a.dist < b.dist end)
                return chests
            end
        end
    end
    for _, c in ipairs(Workspace:GetChildren()) do
        local n = c.Name:lower()
        if (n:find("chest") or n:find("treasure") or n:find("rương"))
            and not n:find("gui") and not n:find("remote") then
            add(c)
        end
    end
    table.sort(chests, function(a, b) return a.dist < b.dist end)
    return chests
end

local function getBeli()
    local ok, v = pcall(function()
        if LocalPlayer:FindFirstChild("leaderstats") then
            local b = LocalPlayer.leaderstats:FindFirstChild("Beli") or LocalPlayer.leaderstats:FindFirstChild("Money")
            if b then return b.Value end
        end
    end)
    if ok and v then return v end
    ok, v = pcall(function()
        if LocalPlayer:FindFirstChild("Data") then
            local b = LocalPlayer.Data:FindFirstChild("Beli") or LocalPlayer.Data:FindFirstChild("Money")
            if b then return b.Value end
        end
    end)
    return ok and v or nil
end

task.spawn(function()
    while task.wait(0.4) do
        if not Config.farmChest then continue end
        local chests = getAllChests()
        if #chests == 0 then task.wait(1); continue end
        local target = chests[1]
        local char = LocalPlayer.Character
        if not char then task.wait(1); continue end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then task.wait(1); continue end
        local before = getBeli() or 0
        pcall(function() hrp.CFrame = CFrame.new(target.part.Position + Vector3.new(0, 1, 0)) end)
        task.wait(Config.chestTimeout / 1000)
        local after = getBeli() or 0
        if after <= before then
            pcall(function()
                local prompt = target.obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then
                    if fireproximityprompt then fireproximityprompt(prompt)
                    else prompt:InputHoldBegin(); task.wait(0.15); prompt:InputHoldEnd() end
                end
            end)
            pcall(function()
                if firetouchinterest then
                    firetouchinterest(hrp, target.part, 0)
                    task.wait(0.05)
                    firetouchinterest(hrp, target.part, 1)
                end
            end)
            task.wait(0.3)
        end
    end
end)

-- ============ ESP CHEST ============
local chestESP = {}
task.spawn(function()
    while task.wait(1) do
        if Config.espChest then
            local chests = getAllChests()
            local curr = {}
            for _, c in ipairs(chests) do
                curr[c.obj] = true
                if not chestESP[c.obj] then
                    local hl = Instance.new("Highlight")
                    hl.FillColor = Color3.fromRGB(255, 215, 0)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 0)
                    hl.FillTransparency = 0.5
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Adornee = c.obj
                    hl.Parent = CoreGui
                    chestESP[c.obj] = hl
                end
            end
            for obj, hl in pairs(chestESP) do
                if not curr[obj] or not obj.Parent then
                    pcall(function() hl:Destroy() end)
                    chestESP[obj] = nil
                end
            end
        else
            for obj, hl in pairs(chestESP) do pcall(function() hl:Destroy() end) end
            chestESP = {}
        end
    end
end)

-- ============ AUTO FRUIT ============
local function getFruits()
    local fs = {}
    for _, obj in ipairs(Workspace:GetChildren()) do
        local n = obj.Name
        if (n:find("Fruit") or n:find("Devil"))
            and not n:find("ESP") and not n:find("Remote") and not n:find("Gui") then
            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
            if part then table.insert(fs, {obj = obj, part = part}) end
        end
    end
    return fs
end
local fruitESP = {}
task.spawn(function()
    while task.wait(0.8) do
        local fs = getFruits()
        if Config.espFruit then
            local curr = {}
            for _, f in ipairs(fs) do
                curr[f.obj] = true
                if not fruitESP[f.obj] then
                    local hl = Instance.new("Highlight")
                    hl.FillColor = Color3.fromRGB(255, 0, 255)
                    hl.OutlineColor = Color3.fromRGB(255, 105, 180)
                    hl.FillTransparency = 0.3
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Adornee = f.obj
                    hl.Parent = CoreGui
                    fruitESP[f.obj] = hl
                end
            end
            for obj, hl in pairs(fruitESP) do
                if not curr[obj] or not obj.Parent then
                    pcall(function() hl:Destroy() end)
                    fruitESP[obj] = nil
                end
            end
        else
            for obj, hl in pairs(fruitESP) do pcall(function() hl:Destroy() end) end
            fruitESP = {}
        end
        if Config.autoFruit and #fs > 0 and LocalPlayer.Character then
            local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local nearest, ndist = nil, math.huge
                for _, f in ipairs(fs) do
                    local d = (f.part.Position - hrp.Position).Magnitude
                    if d < ndist then ndist = d; nearest = f end
                end
                if nearest and ndist < 2000 then
                    pcall(function()
                        TweenService:Create(hrp, TweenInfo.new(math.clamp(ndist / 200, 0.3, 3)),
                            {CFrame = CFrame.new(nearest.part.Position + Vector3.new(0, 3, 0))}):Play()
                    end)
                end
            end
        end
    end
end)

-- ============ XUYÊN TƯỜNG ============
task.spawn(function()
    local was = false
    while task.wait(0.5) do
        if Config.xray then
            was = true
            for _, obj in ipairs(Workspace:GetChildren()) do
                if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" and not obj:FindFirstChild("Humanoid") then
                    pcall(function() obj.LocalTransparencyModifier = 0.1 end)
                end
            end
        elseif was then
            was = false
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") then pcall(function() obj.LocalTransparencyModifier = 0 end) end
            end
        end
    end
end)

-- ============ FIX LAG GAME (TOÀN DIỆN) ============
local savedLighting = {}
local function isPlayerChar(obj)
    local p = obj
    while p and p ~= Workspace do
        if p:IsA("Model") and Players:GetPlayerFromCharacter(p) then return true end
        p = p.Parent
    end
    return false
end

local function disableLightingFX()
    for _, e in pairs(Lighting:GetChildren()) do
        if e:IsA("Atmosphere") or e:IsA("BloomEffect") or e:IsA("SunRaysEffect")
            or e:IsA("ColorCorrectionEffect") or e:IsA("DepthOfFieldEffect") then
            if e ~= blurEffect then
                savedLighting[e] = e.Enabled
                pcall(function() e.Enabled = false end)
            end
        end
    end
end

local function restoreLightingFX()
    for e, st in pairs(savedLighting) do
        if e and e.Parent then pcall(function() e.Enabled = st end) end
    end
    savedLighting = {}
end

local function applyLagFix(level)
    pcall(function()
        if level == 3 then settings().Rendering.QualityLevel = 1
        elseif level == 2 then settings().Rendering.QualityLevel = 3
        else settings().Rendering.QualityLevel = 5 end
    end)
    disableLightingFX()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.Outlines = false
        Lighting.FogEnd = 100000
    end)
    pcall(function()
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
        end
    end)
end

local function removeLagFix()
    pcall(function() settings().Rendering.QualityLevel = 10 end)
    restoreLightingFX()
    pcall(function()
        Lighting.GlobalShadows = true
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        Lighting.Outlines = true
    end)
    pcall(function()
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0.15
            terrain.WaterWaveSpeed = 5
            terrain.WaterReflectance = 0.2
            terrain.WaterTransparency = 0.5
        end
    end)
end

task.spawn(function()
    local lastLevel = -1
    while task.wait(1) do
        if Config.lagLevel ~= lastLevel then
            if Config.lagLevel > 0 then applyLagFix(Config.lagLevel)
            else removeLagFix() end
            lastLevel = Config.lagLevel
        end
        -- Liên tục disable particle mới spawn
        if Config.lagLevel > 0 then
            task.spawn(function()
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire")
                        or obj:IsA("Trail") or obj:IsA("Beam") then
                        if not isPlayerChar(obj) then
                            pcall(function() obj.Enabled = false end)
                        end
                    end
                    task.wait()
                end
            end)
        end
    end
end)

-- ============ ESC ============
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Escape and isOpen then closeMenu() end
end)

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "MENU 006 HUB v7",
        Text = "✅ Load xong! Aim = giữ chuột trái khi bắn.",
        Duration = 5
    })
end)

print("════════════════════════════════════")
print("  ✅ MENU 006 HUB v7")
print("  📐 Menu 420x400 (nhỏ gọn)")
print("  🕊 Fly: BodyVelocity mượt, không giật")
print("  🎯 Silent aim: bấm chuột trái → snap tới địch")
print("  🚀 Fix lag: Lighting + Terrain + Particles")
print("════════════════════════════════════")