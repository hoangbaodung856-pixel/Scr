--[[
    ULTIMATE UI LIBRARY (V9) — Fluent Edition
    Viết lại từ đầu, API tương thích Fluent (dawid-scripts) + thêm nhiều tính năng.

    ĐÃ BỎ: nút bóng nổi (floating ball). Chỉ còn GUI.
      • Thu nhỏ (—)  : gập cửa sổ còn thanh tiêu đề, bấm lại để mở ra
      • Phím tắt     : MinimizeKey (mặc định LeftControl) ẩn/hiện toàn bộ cửa sổ
      • Phóng to     : nút Max / Restore, kéo góc phải dưới để đổi kích thước

    ELEMENT: Button, Toggle, Slider, Dropdown (Single/Multi/Search/AllowNull), Input,
             Keybind (Toggle/Hold/Always), Colorpicker (+Transparency), Paragraph, Label,
             Divider, ProgressBar, Section (lồng element)
    KHÁC   : Acrylic blur thật, spring animation, 8 theme, Dialog, Notify (có Type),
             icon Lucide (818 icon), Options/Flags, SaveManager, InterfaceManager.
--]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

local genv = (typeof(getgenv) == "function" and getgenv()) or _G
if genv.UltimateUI and type(genv.UltimateUI.Destroy) == "function" then
    pcall(function() genv.UltimateUI:Destroy() end)
end

local Library = {
    Version = "9.0",
    Options = {},
    Unloaded = false,
    Window = nil,
    Theme = "Dark",
    UseAcrylic = false,
    Acrylic = false,
    Transparency = true,
    MinimizeKey = Enum.KeyCode.LeftControl,
    DialogOpen = false,
    Strings = {
        Close = "Đóng", CloseConfirm = "Bạn có chắc muốn đóng giao diện không?",
        Yes = "Có", No = "Không", Done = "Xong", Cancel = "Hủy", Search = "Tìm kiếm...",
    },
}

-- ==========================================
-- ICONS (Lucide)
-- ==========================================
--@@ICONS@@

-- ==========================================
-- FILE SYSTEM (executor)
-- ==========================================
local FS = {
    write = writefile, read = readfile, isfile = isfile, isfolder = isfolder,
    makefolder = makefolder, list = listfiles, delete = delfile,
}
local hasFS = FS.write ~= nil and FS.read ~= nil and FS.isfile ~= nil

-- ==========================================
-- THEMES (bảng màu Fluent, thiếu key thì kế thừa Dark)
-- ==========================================
local C = Color3.fromRGB

local Dark = {
    Name = "Dark", Accent = C(96, 205, 255), AcrylicMain = C(60, 60, 60), AcrylicBorder = C(90, 90, 90),
    AcrylicGradient = ColorSequence.new(C(40, 40, 40), C(40, 40, 40)), AcrylicNoise = 0.9,
    TitleBarLine = C(75, 75, 75), Tab = C(120, 120, 120), Element = C(120, 120, 120),
    ElementBorder = C(35, 35, 35), InElementBorder = C(90, 90, 90), ElementTransparency = 0.87,
    ToggleSlider = C(120, 120, 120), ToggleToggled = C(0, 0, 0), SliderRail = C(120, 120, 120),
    DropdownFrame = C(160, 160, 160), DropdownHolder = C(45, 45, 45), DropdownBorder = C(35, 35, 35),
    DropdownOption = C(120, 120, 120), Keybind = C(120, 120, 120), Input = C(160, 160, 160),
    InputFocused = C(10, 10, 10), InputIndicator = C(150, 150, 150), Dialog = C(45, 45, 45),
    DialogHolder = C(35, 35, 35), DialogHolderLine = C(30, 30, 30), DialogButton = C(45, 45, 45),
    DialogButtonBorder = C(80, 80, 80), DialogBorder = C(70, 70, 70), DialogInput = C(55, 55, 55),
    DialogInputLine = C(160, 160, 160), Text = C(240, 240, 240), SubText = C(170, 170, 170),
    Hover = C(120, 120, 120), HoverChange = 0.07,
    Success = C(74, 222, 128), Warning = C(251, 191, 36), Error = C(248, 113, 113),
}

local function makeTheme(over)
    local t = table.clone(Dark)
    for k, v in pairs(over) do t[k] = v end
    return t
end

Library.ThemeData = {
    Dark = Dark,
    Darker = makeTheme({
        Name = "Darker", Accent = C(72, 138, 182), AcrylicMain = C(30, 30, 30), AcrylicBorder = C(60, 60, 60),
        AcrylicGradient = ColorSequence.new(C(25, 25, 25), C(15, 15, 15)), AcrylicNoise = 0.94,
        TitleBarLine = C(65, 65, 65), Tab = C(100, 100, 100), Element = C(70, 70, 70), ElementBorder = C(25, 25, 25),
        InElementBorder = C(55, 55, 55), ElementTransparency = 0.82, DropdownFrame = C(120, 120, 120),
        DropdownHolder = C(35, 35, 35), DropdownBorder = C(25, 25, 25), Dialog = C(35, 35, 35),
        DialogHolder = C(25, 25, 25), DialogHolderLine = C(20, 20, 20), DialogButton = C(35, 35, 35),
        DialogButtonBorder = C(55, 55, 55), DialogBorder = C(50, 50, 50), DialogInput = C(45, 45, 45),
        DialogInputLine = C(120, 120, 120),
    }),
    Light = makeTheme({
        Name = "Light", Accent = C(0, 103, 192), AcrylicMain = C(200, 200, 200), AcrylicBorder = C(120, 120, 120),
        AcrylicGradient = ColorSequence.new(C(255, 255, 255), C(255, 255, 255)), AcrylicNoise = 0.96,
        TitleBarLine = C(160, 160, 160), Tab = C(90, 90, 90), Element = C(255, 255, 255), ElementBorder = C(180, 180, 180),
        InElementBorder = C(150, 150, 150), ElementTransparency = 0.65, ToggleSlider = C(40, 40, 40),
        ToggleToggled = C(255, 255, 255), SliderRail = C(40, 40, 40), DropdownFrame = C(200, 200, 200),
        DropdownHolder = C(240, 240, 240), DropdownBorder = C(200, 200, 200), DropdownOption = C(150, 150, 150),
        Keybind = C(120, 120, 120), Input = C(200, 200, 200), InputFocused = C(100, 100, 100),
        InputIndicator = C(80, 80, 80), Dialog = C(255, 255, 255), DialogHolder = C(240, 240, 240),
        DialogHolderLine = C(228, 228, 228), DialogButton = C(255, 255, 255), DialogButtonBorder = C(190, 190, 190),
        DialogBorder = C(140, 140, 140), DialogInput = C(250, 250, 250), DialogInputLine = C(160, 160, 160),
        Text = C(0, 0, 0), SubText = C(40, 40, 40), Hover = C(50, 50, 50), HoverChange = 0.16,
    }),
    Rose = makeTheme({
        Name = "Rose", Accent = C(180, 55, 90), AcrylicMain = C(40, 40, 40), AcrylicBorder = C(130, 90, 110),
        AcrylicGradient = ColorSequence.new(C(190, 60, 135), C(165, 50, 70)), AcrylicNoise = 0.92,
        TitleBarLine = C(140, 85, 105), Tab = C(180, 140, 160), Element = C(200, 120, 170), ElementBorder = C(110, 70, 85),
        InElementBorder = C(120, 90, 90), ElementTransparency = 0.86, ToggleSlider = C(200, 120, 170),
        SliderRail = C(200, 120, 170), DropdownFrame = C(200, 160, 180), DropdownHolder = C(120, 50, 75),
        DropdownBorder = C(90, 40, 55), DropdownOption = C(200, 120, 170), Keybind = C(200, 120, 170),
        Input = C(200, 120, 170), InputFocused = C(20, 10, 30), InputIndicator = C(170, 150, 190),
        Dialog = C(120, 50, 75), DialogHolder = C(95, 40, 60), DialogHolderLine = C(90, 35, 55),
        DialogButton = C(120, 50, 75), DialogButtonBorder = C(155, 90, 115), DialogBorder = C(100, 70, 90),
        DialogInput = C(135, 55, 80), DialogInputLine = C(190, 160, 180), Hover = C(200, 120, 170), HoverChange = 0.04,
    }),
    Aqua = makeTheme({
        Name = "Aqua", Accent = C(60, 165, 165), AcrylicMain = C(20, 20, 20), AcrylicBorder = C(50, 100, 100),
        AcrylicGradient = ColorSequence.new(C(60, 140, 140), C(40, 80, 80)), AcrylicNoise = 0.92,
        TitleBarLine = C(60, 120, 120), Tab = C(140, 180, 180), Element = C(110, 160, 160), ElementBorder = C(40, 70, 70),
        InElementBorder = C(80, 110, 110), ElementTransparency = 0.84, ToggleSlider = C(110, 160, 160),
        SliderRail = C(110, 160, 160), DropdownFrame = C(160, 200, 200), DropdownHolder = C(40, 80, 80),
        DropdownBorder = C(40, 65, 65), DropdownOption = C(110, 160, 160), Keybind = C(110, 160, 160),
        Input = C(110, 160, 160), InputFocused = C(20, 10, 30), InputIndicator = C(130, 170, 170),
        Dialog = C(40, 80, 80), DialogHolder = C(30, 60, 60), DialogHolderLine = C(25, 50, 50),
        DialogButton = C(40, 80, 80), DialogButtonBorder = C(80, 110, 110), DialogBorder = C(50, 100, 100),
        DialogInput = C(45, 90, 90), DialogInputLine = C(130, 170, 170), Hover = C(110, 160, 160), HoverChange = 0.04,
    }),
    Amethyst = makeTheme({
        Name = "Amethyst", Accent = C(97, 62, 167), AcrylicMain = C(20, 20, 20), AcrylicBorder = C(110, 90, 130),
        AcrylicGradient = ColorSequence.new(C(85, 57, 139), C(40, 25, 65)), AcrylicNoise = 0.92,
        TitleBarLine = C(95, 75, 110), Tab = C(160, 140, 180), Element = C(140, 120, 160), ElementBorder = C(60, 50, 70),
        InElementBorder = C(100, 90, 110), ElementTransparency = 0.87, ToggleSlider = C(140, 120, 160),
        SliderRail = C(140, 120, 160), DropdownFrame = C(170, 160, 200), DropdownHolder = C(60, 45, 80),
        DropdownBorder = C(50, 40, 65), DropdownOption = C(140, 120, 160), Keybind = C(140, 120, 160),
        Input = C(140, 120, 160), InputFocused = C(20, 10, 30), InputIndicator = C(170, 150, 190),
        Dialog = C(60, 45, 80), DialogHolder = C(45, 30, 65), DialogHolderLine = C(40, 25, 60),
        DialogButton = C(60, 45, 80), DialogButtonBorder = C(95, 80, 110), DialogBorder = C(85, 70, 100),
        DialogInput = C(70, 55, 85), DialogInputLine = C(175, 160, 190), Hover = C(140, 120, 160), HoverChange = 0.04,
    }),
    Midnight = makeTheme({
        Name = "Midnight", Accent = C(168, 85, 247), AcrylicMain = C(25, 22, 35), AcrylicBorder = C(80, 60, 110),
        AcrylicGradient = ColorSequence.new(C(45, 25, 70), C(20, 15, 35)), AcrylicNoise = 0.93,
        TitleBarLine = C(70, 55, 95), Tab = C(150, 130, 180), Element = C(130, 110, 160), ElementBorder = C(45, 35, 60),
        InElementBorder = C(85, 70, 110), ElementTransparency = 0.86, ToggleSlider = C(130, 110, 160),
        SliderRail = C(130, 110, 160), DropdownFrame = C(160, 140, 190), DropdownHolder = C(40, 32, 58),
        DropdownBorder = C(35, 28, 50), DropdownOption = C(130, 110, 160), Keybind = C(130, 110, 160),
        Input = C(130, 110, 160), InputIndicator = C(160, 140, 190), Dialog = C(40, 32, 58),
        DialogHolder = C(30, 24, 45), DialogHolderLine = C(25, 20, 38), DialogButton = C(40, 32, 58),
        DialogButtonBorder = C(85, 70, 110), DialogBorder = C(75, 60, 100), DialogInput = C(50, 40, 70),
        DialogInputLine = C(150, 130, 180), Hover = C(130, 110, 160), HoverChange = 0.05,
    }),
    Emerald = makeTheme({
        Name = "Emerald", Accent = C(16, 185, 129), AcrylicMain = C(20, 28, 25), AcrylicBorder = C(50, 100, 85),
        AcrylicGradient = ColorSequence.new(C(30, 90, 70), C(15, 35, 28)), AcrylicNoise = 0.93,
        TitleBarLine = C(50, 95, 80), Tab = C(130, 180, 160), Element = C(100, 160, 140), ElementBorder = C(30, 55, 47),
        InElementBorder = C(70, 110, 95), ElementTransparency = 0.86, ToggleSlider = C(100, 160, 140),
        SliderRail = C(100, 160, 140), DropdownFrame = C(150, 200, 180), DropdownHolder = C(30, 55, 47),
        DropdownBorder = C(25, 45, 38), DropdownOption = C(100, 160, 140), Keybind = C(100, 160, 140),
        Input = C(100, 160, 140), InputIndicator = C(130, 180, 160), Dialog = C(30, 55, 47),
        DialogHolder = C(22, 42, 35), DialogHolderLine = C(18, 35, 29), DialogButton = C(30, 55, 47),
        DialogButtonBorder = C(70, 110, 95), DialogBorder = C(50, 95, 80), DialogInput = C(38, 68, 58),
        DialogInputLine = C(130, 180, 160), Hover = C(100, 160, 140), HoverChange = 0.05,
    }),
}
Library.Themes = { "Dark", "Darker", "Light", "Rose", "Aqua", "Amethyst", "Midnight", "Emerald" }

local Theme = Library.ThemeData.Dark

-- ==========================================
-- CREATOR
-- ==========================================
local GOTHAM = "rbxasset://fonts/families/GothamSSm.json"
local F_REG = Font.new(GOTHAM)
local F_MED = Font.new(GOTHAM, Enum.FontWeight.Medium)
local F_SEMI = Font.new(GOTHAM, Enum.FontWeight.SemiBold)

local Registry = setmetatable({}, { __mode = "k" })
local Signals = {}
local ThemeCallbacks = {}

local ClassDefaults = {
    Frame = { BorderSizePixel = 0 },
    TextButton = { BorderSizePixel = 0, AutoButtonColor = false, Text = "", FontFace = F_REG, TextSize = 13, BackgroundColor3 = Color3.new(1, 1, 1) },
    TextLabel = { BorderSizePixel = 0, BackgroundTransparency = 1, FontFace = F_REG, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Text = "" },
    TextBox = { BorderSizePixel = 0, FontFace = F_REG, TextSize = 13, ClearTextOnFocus = false, Text = "", BackgroundColor3 = Color3.new(1, 1, 1) },
    ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
    ImageButton = { BorderSizePixel = 0, BackgroundTransparency = 1, AutoButtonColor = false },
    ScrollingFrame = { BorderSizePixel = 0, BackgroundTransparency = 1, CanvasSize = UDim2.new() },
}

local function New(class, props, children)
    local inst = Instance.new(class)
    local defaults = ClassDefaults[class]
    if defaults then for k, v in pairs(defaults) do inst[k] = v end end
    local tag, parent
    for k, v in pairs(props or {}) do
        if k == "ThemeTag" then tag = v
        elseif k == "Parent" then parent = v
        else inst[k] = v end
    end
    if tag then
        Registry[inst] = tag
        for prop, key in pairs(tag) do inst[prop] = Theme[key] end
    end
    for _, c in ipairs(children or {}) do c.Parent = inst end
    if parent then inst.Parent = parent end
    return inst
end

local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Pad(l, t, r, b)
    return New("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0), PaddingBottom = UDim.new(0, b or 0),
    })
end
local function List(padding, extra)
    local p = { Padding = UDim.new(0, padding or 0), SortOrder = Enum.SortOrder.LayoutOrder }
    for k, v in pairs(extra or {}) do p[k] = v end
    return New("UIListLayout", p)
end
local function Stroke(colorKey, transparency, thickness)
    return New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = transparency or 0,
        Thickness = thickness or 1, ThemeTag = { Color = colorKey },
    })
end
local function Label(props, children)
    local p = { ThemeTag = { TextColor3 = "Text" } }
    for k, v in pairs(props or {}) do p[k] = v end
    return New("TextLabel", p, children)
end

local function AddSignal(signal, fn)
    local c = signal:Connect(fn)
    table.insert(Signals, c)
    return c
end

local function Tween(inst, time, props, style)
    local tw = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function isPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function inside(gui, pos)
    local p, s = gui.AbsolutePosition, gui.AbsoluteSize
    return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

local function toHex(c)
    return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function fromHex(s)
    s = tostring(s):gsub("[#%s]", "")
    if #s == 3 then s = s:sub(1, 1):rep(2) .. s:sub(2, 2):rep(2) .. s:sub(3, 3):rep(2) end
    if not s:match("^%x%x%x%x%x%x$") then return nil end
    return Color3.fromRGB(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16))
end

function Library.Round(n, d)
    d = d or 0
    if d <= 0 then return math.floor(n + 0.5) end
    return tonumber(string.format("%." .. d .. "f", n))
end

function Library:GetIcon(name)
    if name == nil or name == "" then return nil end
    if type(name) == "number" then return "rbxassetid://" .. name end
    name = tostring(name)
    if name:find("rbxassetid://", 1, true) or name:find("rbxasset://", 1, true) then return name end
    name = name:gsub("^lucide%-", "")
    local id = Icons[name]
    if id then return "rbxassetid://" .. id end
    return nil
end

-- ==========================================
-- SPRING MOTOR (1 vòng Heartbeat dùng chung)
-- ==========================================
local Motors = {}
local MotorConn = nil

local function MotorStep(dt)
    dt = math.min(dt, 1 / 20)
    local list = {}
    for m in pairs(Motors) do list[#list + 1] = m end
    for _, m in ipairs(list) do
        local steps = math.max(1, math.ceil(dt / (1 / 120)))
        local h = dt / steps
        for _ = 1, steps do
            local acc = -m.w * m.w * (m.x - m.g) - 2 * m.z * m.w * m.v
            m.v = m.v + acc * h
            m.x = m.x + m.v * h
        end
        if math.abs(m.x - m.g) < 1e-3 and math.abs(m.v) < 1e-3 then
            m.x, m.v = m.g, 0
            Motors[m] = nil
        end
        m.apply(m.x)
    end
    if next(Motors) == nil and MotorConn then
        MotorConn:Disconnect()
        MotorConn = nil
    end
end

local function Motor(initial, apply, freq, damping)
    local m = { x = initial, v = 0, g = initial, w = (freq or 6) * 2 * math.pi, z = damping or 1, apply = apply }
    function m.Set(goal, instant)
        m.g = goal
        if instant then
            m.x, m.v = goal, 0
            Motors[m] = nil
            apply(goal)
        else
            Motors[m] = true
            if not MotorConn then MotorConn = RunService.Heartbeat:Connect(MotorStep) end
        end
    end
    apply(initial)
    return m
end

local function SpringMotor(initial, inst, prop, freq, damping)
    local m = Motor(initial, function(v) inst[prop] = v end, freq, damping)
    return m.Set, m
end

-- Kéo giá trị (slider, colorpicker...). Trả về hàm dọn dẹp.
local function DragValue(obj, onUpdate, onEnd)
    local dragging, dragInput, scroller = false, nil, nil
    local conns = {}
    table.insert(conns, obj.InputBegan:Connect(function(input)
        if isPointer(input) then
            dragging, dragInput = true, input
            scroller = obj:FindFirstAncestorWhichIsA("ScrollingFrame")
            if scroller then scroller.ScrollingEnabled = false end
            onUpdate(input.Position)
        end
    end))
    table.insert(conns, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
            onUpdate(input.Position)
        end
    end))
    table.insert(conns, UserInputService.InputEnded:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if scroller then scroller.ScrollingEnabled = true end
            if onEnd then onEnd() end
        end
    end))
    for _, c in ipairs(conns) do table.insert(Signals, c) end
    return function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    end
end

-- ==========================================
-- THEME API
-- ==========================================
function Library:UpdateTheme()
    for inst, tag in pairs(Registry) do
        for prop, key in pairs(tag) do
            pcall(function() inst[prop] = Theme[key] end)
        end
    end
    for _, fn in ipairs(ThemeCallbacks) do pcall(fn) end
end

function Library:SetTheme(name, silent)
    local t = Library.ThemeData[name]
    if not t then return false end
    Library.Theme = name
    Theme = t
    if not silent then Library:UpdateTheme() end
    return true
end

function Library:SetAccent(color)
    Theme.Accent = color
    Library:UpdateTheme()
end

function Library.SafeCallback(fn, ...)
    if not fn then return end
    local ok, err = pcall(fn, ...)
    if not ok then
        err = tostring(err)
        local _, i = err:find(":%d+: ")
        Library:Notify({ Title = "Interface", Content = "Callback error", SubContent = i and err:sub(i + 1) or err, Duration = 5, Type = "Error" })
    end
end
local SafeCallback = Library.SafeCallback

-- ==========================================
-- ACRYLIC (blur thật kiểu Fluent)
-- ==========================================
local Acrylic = {}
do
    local dof, others = nil, {}
    function Acrylic.Init()
        dof = Instance.new("DepthOfFieldEffect")
        dof.FarIntensity = 0
        dof.InFocusRadius = 0.1
        dof.NearIntensity = 1
        local function scan(i) if i:IsA("DepthOfFieldEffect") then others[i] = { enabled = i.Enabled } end end
        for _, c in ipairs(Lighting:GetChildren()) do scan(c) end
        local cam = workspace.CurrentCamera
        if cam then for _, c in ipairs(cam:GetChildren()) do scan(c) end end
        Acrylic.Enable()
    end
    function Acrylic.Enable()
        if not dof then return end
        for i in pairs(others) do i.Enabled = false end
        dof.Parent = Lighting
    end
    function Acrylic.Disable()
        if not dof then return end
        for i, d in pairs(others) do i.Enabled = d.enabled end
        dof.Parent = nil
    end
    function Acrylic.Destroy()
        if dof then
            Acrylic.Disable()
            dof:Destroy()
            dof = nil
        end
        others = {}
    end
end

local function AcrylicBlur(distance)
    distance = distance or 0.001
    local cleanups = {}
    local pos = { tl = Vector2.new(), tr = Vector2.new(), br = Vector2.new() }
    local model = New("Part", {
        Name = "Body", Color = Color3.new(0, 0, 0), Material = Enum.Material.Glass, Size = Vector3.new(1, 1, 0),
        Anchored = true, CanCollide = false, Locked = true, CastShadow = false, Transparency = 0.98,
    }, { New("SpecialMesh", { MeshType = Enum.MeshType.Brick, Offset = Vector3.new(0, 0, -1e-6) }) })
    model.Parent = workspace

    local function toWorld(loc)
        local ray = workspace.CurrentCamera:ScreenPointToRay(loc.X, loc.Y)
        return ray.Origin + ray.Direction * distance
    end
    local function render()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local cf = cam.CFrame
        local tl, tr, br = toWorld(pos.tl), toWorld(pos.tr), toWorld(pos.br)
        local w, h = (tr - tl).Magnitude, (tr - br).Magnitude
        model.CFrame = CFrame.fromMatrix((tl + br) / 2, cf.XVector, cf.YVector, cf.ZVector)
        model.Mesh.Scale = Vector3.new(w, h, 0)
    end
    local function onChange(rbx)
        local cam = workspace.CurrentCamera
        if not cam then return end
        local offset = cam.ViewportSize.Y * (56 - 8) / 2560 + 8
        local size = rbx.AbsoluteSize - Vector2.new(offset, offset)
        local p = rbx.AbsolutePosition + Vector2.new(offset / 2, offset / 2)
        pos.tl, pos.tr, pos.br = p, p + Vector2.new(size.X, 0), p + size
        task.spawn(render)
    end
    local cam = workspace.CurrentCamera
    if cam then
        table.insert(cleanups, cam:GetPropertyChangedSignal("CFrame"):Connect(render))
        table.insert(cleanups, cam:GetPropertyChangedSignal("ViewportSize"):Connect(render))
        table.insert(cleanups, cam:GetPropertyChangedSignal("FieldOfView"):Connect(render))
    end
    task.spawn(render)
    model.Destroying:Connect(function()
        for _, c in ipairs(cleanups) do pcall(function() c:Disconnect() end) end
    end)
    return onChange, model
end

local function AcrylicPaint()
    local paint = {}
    paint.Background = New("Frame", {
        Name = "Background", BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1),
        ThemeTag = { BackgroundColor3 = "AcrylicMain" },
    }, { Corner(8) })
    paint.Frame = New("Frame", {
        Name = "AcrylicPaint", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.9, BackgroundColor3 = Color3.new(1, 1, 1),
    }, {
        New("ImageLabel", {
            Image = "rbxassetid://8992230677", ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(Vector2.new(99, 99), Vector2.new(99, 99)), AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.new(1, 120, 1, 116), Position = UDim2.new(0.5, 0, 0.5, 0),
            ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.7,
        }),
        Corner(8),
        paint.Background,
        New("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.4, Size = UDim2.fromScale(1, 1) }, {
            Corner(8), New("UIGradient", { Rotation = 90, ThemeTag = { Color = "AcrylicGradient" } }),
        }),
        New("ImageLabel", {
            Image = "rbxassetid://9968344105", ImageTransparency = 0.98, ScaleType = Enum.ScaleType.Tile,
            TileSize = UDim2.new(0, 128, 0, 128), Size = UDim2.fromScale(1, 1),
        }, { Corner(8) }),
        New("ImageLabel", {
            Image = "rbxassetid://9968344227", ImageTransparency = 0.9, ScaleType = Enum.ScaleType.Tile,
            TileSize = UDim2.new(0, 128, 0, 128), Size = UDim2.fromScale(1, 1), ThemeTag = { ImageTransparency = "AcrylicNoise" },
        }, { Corner(8) }),
        New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, {
            Corner(8), New("UIStroke", { Transparency = 0.5, Thickness = 1, ThemeTag = { Color = "AcrylicBorder" } }),
        }),
    })
    paint.AddParent = function() end
    paint.SetVisibility = function() end
    if Library.UseAcrylic then
        local onChange, model = AcrylicBlur()
        local blurFrame = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
        AddSignal(blurFrame:GetPropertyChangedSignal("AbsolutePosition"), function() onChange(blurFrame) end)
        AddSignal(blurFrame:GetPropertyChangedSignal("AbsoluteSize"), function() onChange(blurFrame) end)
        blurFrame.Parent = paint.Frame
        paint.Model = model
        paint.SetVisibility = function(v) model.Transparency = v and 0.98 or 1 end
        paint.AddParent = function(parent)
            AddSignal(parent:GetPropertyChangedSignal("Visible"), function() paint.SetVisibility(parent.Visible) end)
        end
    end
    return paint
end

-- ==========================================
-- ELEMENT BASE
-- ==========================================
local Container = {}
Container.__index = Container

local function parseArgs(a, b)
    if type(a) == "string" then return a, b or {} end
    a = a or {}
    return a.Flag or a.Idx, a
end

function Container:_Order()
    self._order = (self._order or 0) + 1
    return self._order
end

local function NewElement(container, title, desc, reserve, hoverable)
    local E = { Container = container, _listeners = {} }
    E.Frame = New("TextButton", {
        Name = "Element", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = Theme.ElementTransparency, LayoutOrder = container:_Order(), Parent = container.Content,
        ThemeTag = { BackgroundColor3 = "Element" },
    }, { Corner(4), Stroke("ElementBorder", 0.65) })

    E.LabelHolder = New("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, -(reserve or 0), 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Parent = E.Frame,
    }, { List(2), Pad(10, 10, 10, 10) })
    E.TitleLabel = Label({
        Text = tostring(title or ""), TextSize = 13, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = E.LabelHolder,
    })
    desc = desc or ""
    E.DescLabel = Label({
        Text = desc, TextSize = 12, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Visible = desc ~= "", LayoutOrder = 2, Parent = E.LabelHolder, ThemeTag = { TextColor3 = "SubText" },
    })

    local setHover = SpringMotor(Theme.ElementTransparency, E.Frame, "BackgroundTransparency", 8)
    if hoverable then
        AddSignal(E.Frame.MouseEnter, function() setHover(Theme.ElementTransparency - Theme.HoverChange) end)
        AddSignal(E.Frame.MouseLeave, function() setHover(Theme.ElementTransparency) end)
        AddSignal(E.Frame.MouseButton1Down, function() setHover(Theme.ElementTransparency + Theme.HoverChange) end)
        AddSignal(E.Frame.MouseButton1Up, function() setHover(Theme.ElementTransparency - Theme.HoverChange) end)
    end
    table.insert(ThemeCallbacks, function() setHover(Theme.ElementTransparency, true) end)

    function E:SetTitle(t) self.TitleLabel.Text = tostring(t) end
    function E:SetDesc(t)
        t = t or ""
        self.DescLabel.Text = t
        self.DescLabel.Visible = t ~= ""
    end
    function E:SetVisible(v) self.Frame.Visible = v end
    function E:Destroy()
        if self.Idx and Library.Options[self.Idx] == self then Library.Options[self.Idx] = nil end
        if self._onDestroy then self._onDestroy() end
        self.Frame:Destroy()
    end
    function E:OnChanged(fn)
        table.insert(self._listeners, fn)
        return self
    end
    function E:_Fire(...)
        SafeCallback(self.Callback, ...)
        for _, fn in ipairs(self._listeners) do SafeCallback(fn, ...) end
    end
    return E
end

local function register(E, idx)
    if idx then
        E.Idx = idx
        Library.Options[idx] = E
    end
    return E
end

-- ------------------------------------------
-- Section
-- ------------------------------------------
function Container:AddSection(title)
    local sec = setmetatable({ Window = self.Window, Page = self.Page, _order = 0 }, Container)
    sec.Frame = New("Frame", {
        Name = "Section", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = self:_Order(), Parent = self.Content,
    }, { List(5) })
    sec.Header = Label({
        Text = tostring(title or ""), TextSize = 16, FontFace = F_SEMI, Size = UDim2.new(1, 0, 0, 28),
        TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = 0, Parent = sec.Frame,
    }, { Pad(2, 0, 0, 2) })
    sec.Content = sec.Frame
    function sec:SetTitle(t) self.Header.Text = tostring(t) end
    function sec:SetVisible(v) self.Frame.Visible = v end
    function sec:Destroy() self.Frame:Destroy() end
    return sec
end

-- ------------------------------------------
-- Paragraph / Label / Divider
-- ------------------------------------------
function Container:AddParagraph(opts)
    opts = opts or {}
    local E = NewElement(self, opts.Title or "", opts.Content or "", 0, false)
    E.Type = "Paragraph"
    E.TitleLabel.FontFace = F_MED
    function E:SetContent(t) self:SetDesc(t) end
    return E
end

function Container:AddLabel(text)
    if type(text) == "table" then text = text.Text or text.Title end
    local lbl = Label({
        Name = "Label", Text = tostring(text or ""), TextSize = 13, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_Order(), Parent = self.Content,
        ThemeTag = { TextColor3 = "SubText" },
    }, { Pad(4, 2, 4, 2) })
    local obj = { Instance = lbl, Type = "Label" }
    function obj:SetText(t) lbl.Text = tostring(t) end
    function obj:SetVisible(v) lbl.Visible = v end
    function obj:Destroy() lbl:Destroy() end
    return obj
end

function Container:AddDivider()
    local f = New("Frame", { Name = "Divider", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 10), LayoutOrder = self:_Order(), Parent = self.Content })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), BackgroundTransparency = 0.5, Parent = f, ThemeTag = { BackgroundColor3 = "ElementBorder" } })
    local obj = { Instance = f, Type = "Divider" }
    function obj:Destroy() f:Destroy() end
    return obj
end

-- ------------------------------------------
-- Button
-- ------------------------------------------
function Container:AddButton(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Button", opts.Description, 36, true)
    E.Type, E.Callback = "Button", opts.Callback
    New("ImageLabel", {
        Image = Library:GetIcon("chevron-right") or "", Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0), ImageTransparency = 0.3, Parent = E.Frame, ThemeTag = { ImageColor3 = "Text" },
    })
    AddSignal(E.Frame.MouseButton1Click, function() E:_Fire() end)
    function E:Fire() self:_Fire() end
    return register(E, idx)
end

-- ------------------------------------------
-- Toggle
-- ------------------------------------------
function Container:AddToggle(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Toggle", opts.Description, 64, true)
    E.Type, E.Callback, E.Value = "Toggle", opts.Callback, opts.Default == true

    local track = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 20),
        BackgroundTransparency = 1, Parent = E.Frame, ThemeTag = { BackgroundColor3 = "Accent" },
    }, { Corner(10) })
    local trackStroke = New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Parent = track })
    local knob = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, 4, 0.5, 0), Parent = track,
    }, { Corner(7) })

    local function apply(t)
        track.BackgroundTransparency = 1 - t
        trackStroke.Color = Theme.ToggleSlider:Lerp(Theme.Accent, t)
        knob.BackgroundColor3 = Theme.ToggleSlider:Lerp(Theme.ToggleToggled, t)
        local s = 12 + 2 * t
        knob.Size = UDim2.fromOffset(s, s)
        knob.Position = UDim2.new(0, 4 + 18 * t, 0.5, 0)
    end
    local m = Motor(E.Value and 1 or 0, apply, 8)
    table.insert(ThemeCallbacks, function() apply(m.x) end)

    function E:SetValue(v, silent)
        v = v == true
        local changed = v ~= self.Value
        self.Value = v
        m.Set(v and 1 or 0)
        if changed and not silent then self:_Fire(v) end
    end
    AddSignal(E.Frame.MouseButton1Click, function() E:SetValue(not E.Value) end)
    return register(E, idx)
end

-- ------------------------------------------
-- Slider
-- ------------------------------------------
function Container:AddSlider(a, b)
    local idx, opts = parseArgs(a, b)
    local min, max = opts.Min or 0, opts.Max or 100
    local rounding = opts.Rounding or 0
    local inc = opts.Increment
    local E = NewElement(self, opts.Title or "Slider", opts.Description, 224, true)
    E.Type, E.Callback, E.Min, E.Max, E.Rounding = "Slider", opts.Callback, min, max, rounding

    local function fix(v)
        v = math.clamp(v, min, max)
        if inc and inc > 0 then v = min + math.floor((v - min) / inc + 0.5) * inc end
        return Library.Round(math.clamp(v, min, max), rounding)
    end
    E.Value = fix(opts.Default or min)

    local right = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(206, 22), Parent = E.Frame,
    })
    local box = New("TextBox", {
        Size = UDim2.fromOffset(46, 22), BackgroundTransparency = 0.9, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
        Parent = right, ThemeTag = { BackgroundColor3 = "Input", TextColor3 = "Text" },
    }, { Corner(4), Stroke("InElementBorder", 0.5) })
    local hit = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(56, 0), Size = UDim2.fromOffset(150, 22), Parent = right })
    local rail = New("Frame", {
        Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0.5, -2), BackgroundTransparency = 0.6, Parent = hit,
        ThemeTag = { BackgroundColor3 = "SliderRail" },
    }, { Corner(2) })
    local fill = New("Frame", { Size = UDim2.fromScale(0, 1), Parent = rail, ThemeTag = { BackgroundColor3 = "Accent" } }, { Corner(2) })
    local knob = New("Frame", {
        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Parent = hit,
        ThemeTag = { BackgroundColor3 = "Text" },
    }, { Corner(7), New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 2, ThemeTag = { Color = "Accent" } }) })

    local function frac(v) if max == min then return 0 end return (v - min) / (max - min) end
    local setFrac = Motor(frac(E.Value), function(f)
        fill.Size = UDim2.fromScale(f, 1)
        knob.Position = UDim2.new(f, 0, 0.5, 0)
    end, 14).Set
    box.Text = tostring(E.Value)

    function E:SetValue(v, silent)
        v = tonumber(v)
        if not v then return end
        v = fix(v)
        local changed = v ~= self.Value
        self.Value = v
        box.Text = tostring(v)
        setFrac(frac(v))
        if changed and not silent then self:_Fire(v) end
    end

    local cleanup = DragValue(hit, function(pos)
        local f = math.clamp((pos.X - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
        E:SetValue(min + (max - min) * f)
    end)
    E._onDestroy = cleanup
    AddSignal(box.FocusLost, function()
        local n = tonumber(box.Text)
        if n then E:SetValue(n) else box.Text = tostring(E.Value) end
    end)
    return register(E, idx)
end

-- ------------------------------------------
-- Input
-- ------------------------------------------
function Container:AddInput(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Input", opts.Description, 174, true)
    E.Type, E.Callback, E.Value = "Input", opts.Callback, tostring(opts.Default or "")
    E.Numeric, E.Finished = opts.Numeric == true, opts.Finished == true

    local boxFrame = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(154, 28),
        BackgroundTransparency = 0.9, ClipsDescendants = true, Parent = E.Frame, ThemeTag = { BackgroundColor3 = "Input" },
    }, { Corner(4), Stroke("InElementBorder", 0.5) })
    local tb = New("TextBox", {
        Size = UDim2.new(1, -16, 1, -2), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, Text = E.Value, PlaceholderText = opts.Placeholder or "",
        ClipsDescendants = true, Parent = boxFrame, ThemeTag = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
    })
    local indicator = New("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 1),
        Parent = boxFrame, ThemeTag = { BackgroundColor3 = "InputIndicator" },
    })

    local setting = false
    function E:SetValue(v, silent)
        v = tostring(v or "")
        setting = true
        tb.Text = v
        setting = false
        self.Value = v
        if not silent then self:_Fire(v) end
    end

    AddSignal(tb:GetPropertyChangedSignal("Text"), function()
        if setting then return end
        if E.Numeric then
            local cleaned = tb.Text:gsub("[^%d%.%-]", "")
            if cleaned ~= tb.Text then
                setting = true
                tb.Text = cleaned
                setting = false
            end
        end
        E.Value = tb.Text
        if not E.Finished then E:_Fire(E.Value) end
    end)
    AddSignal(tb.Focused, function()
        indicator.BackgroundColor3 = Theme.Accent
        Tween(indicator, 0.15, { Size = UDim2.new(1, 0, 0, 2) })
    end)
    AddSignal(tb.FocusLost, function(enter)
        indicator.BackgroundColor3 = Theme.InputIndicator
        Tween(indicator, 0.15, { Size = UDim2.new(1, 0, 0, 1) })
        if E.Finished and enter then E:_Fire(E.Value) end
    end)
    return register(E, idx)
end

-- ------------------------------------------
-- Dropdown
-- ------------------------------------------
function Container:AddDropdown(a, b)
    local idx, opts = parseArgs(a, b)
    local multi = opts.Multi == true
    local values = {}
    for _, v in ipairs(opts.Values or {}) do table.insert(values, tostring(v)) end

    local E = NewElement(self, opts.Title or "Dropdown", opts.Description, 182, true)
    E.Type, E.Callback, E.Multi, E.Values, E.AllowNull = "Dropdown", opts.Callback, multi, values, opts.AllowNull == true
    E.Value = multi and {} or nil

    local d = opts.Default
    if multi then
        if type(d) == "table" then
            for k, v in pairs(d) do
                if type(k) == "number" then
                    local name = type(v) == "number" and values[v] or v
                    if name then E.Value[tostring(name)] = true end
                elseif v then
                    E.Value[k] = true
                end
            end
        end
    else
        if type(d) == "number" then E.Value = values[d]
        elseif type(d) == "string" then E.Value = d end
    end

    local box = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(160, 28),
        BackgroundTransparency = 0.9, Parent = E.Frame, ThemeTag = { BackgroundColor3 = "DropdownFrame" },
    }, { Corner(4), Stroke("InElementBorder", 0.5) })
    local shown = Label({
        Size = UDim2.new(1, -32, 1, 0), Position = UDim2.fromOffset(10, 0), TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = box,
    })
    local chev = New("ImageLabel", {
        Image = Library:GetIcon("chevron-down") or "", Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0), Parent = box, ThemeTag = { ImageColor3 = "Text" },
    })

    local root = Library.Window.Root
    local hasSearch = opts.Search == true or (opts.Search ~= false and #values > 10)
    local searchH = hasSearch and 30 or 0
    local holder = New("Frame", {
        Name = "DropdownHolder", Visible = false, ZIndex = 20, ClipsDescendants = true, Size = UDim2.fromOffset(160, 0),
        Parent = root, ThemeTag = { BackgroundColor3 = "DropdownHolder" },
    }, { Corner(7), Stroke("DropdownBorder", 0), Pad(4, 4, 4, 4) })
    local search
    if hasSearch then
        search = New("TextBox", {
            Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 0.9, PlaceholderText = Library.Strings.Search, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, Parent = holder,
            ThemeTag = { BackgroundColor3 = "DialogInput", TextColor3 = "Text", PlaceholderColor3 = "SubText" },
        }, { Corner(5), Pad(8, 0, 8, 0) })
    end
    local list = New("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -searchH), Position = UDim2.fromOffset(0, searchH), ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.9, AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = holder,
        ThemeTag = { ScrollBarImageColor3 = "SubText" },
    }, { List(2) })

    local buttons = {}
    local isOpen = false
    local token = 0

    local function isSel(v)
        if multi then return E.Value[v] == true end
        return E.Value == v
    end
    local function refreshDisplay()
        if multi then
            local out = {}
            for _, v in ipairs(values) do if E.Value[v] then table.insert(out, v) end end
            shown.Text = #out > 0 and table.concat(out, ", ") or "--"
        else
            shown.Text = E.Value or "--"
        end
    end
    local function paintAll() for v, o in pairs(buttons) do o.setSel(isSel(v)) end end

    local function visibleCount()
        local n = 0
        for _, o in pairs(buttons) do if o.Btn.Visible then n = n + 1 end end
        return n
    end
    local function holderHeight() return math.max(math.min(visibleCount(), 6) * 32 + 8 + searchH, 44) end

    local function closeList()
        if not isOpen then return end
        isOpen = false
        token = token + 1
        local my = token
        Tween(chev, 0.2, { Rotation = 0 })
        Tween(holder, 0.18, { Size = UDim2.fromOffset(holder.Size.X.Offset, 0) })
        task.delay(0.2, function() if my == token then holder.Visible = false end end)
    end

    local function openList()
        local win = Library.Window
        win:CloseOverlays(E)
        isOpen = true
        token = token + 1
        if search then search.Text = "" end
        for _, o in pairs(buttons) do o.Btn.Visible = true end
        local bp = box.AbsolutePosition - root.AbsolutePosition
        local w = math.max(box.AbsoluteSize.X, 160)
        local h = holderHeight()
        local y = bp.Y + box.AbsoluteSize.Y + 4
        if y + h > root.AbsoluteSize.Y - 8 then y = bp.Y - h - 4 end
        y = math.max(y, 8)
        holder.Position = UDim2.fromOffset(bp.X + box.AbsoluteSize.X - w, y)
        holder.Size = UDim2.fromOffset(w, 0)
        holder.Visible = true
        Tween(holder, 0.2, { Size = UDim2.fromOffset(w, h) })
        Tween(chev, 0.2, { Rotation = 180 })
    end
    Library.Window._closers[E] = closeList

    local function choose(v)
        if multi then
            if E.Value[v] then E.Value[v] = nil else E.Value[v] = true end
        else
            if E.Value == v then
                if not E.AllowNull then closeList() return end
                E.Value = nil
            else
                E.Value = v
            end
        end
        paintAll()
        refreshDisplay()
        E:_Fire(E.Value)
        if not multi then closeList() end
    end

    local function build()
        for _, o in pairs(buttons) do o.Btn:Destroy() end
        buttons = {}
        for i, v in ipairs(values) do
            local btn = New("TextButton", {
                Size = UDim2.new(1, -4, 0, 30), BackgroundTransparency = 1, LayoutOrder = i, Parent = list,
                ThemeTag = { BackgroundColor3 = "DropdownOption" },
            }, { Corner(5) })
            local pill = New("Frame", {
                Size = UDim2.fromOffset(3, 0), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0),
                Parent = btn, ThemeTag = { BackgroundColor3 = "Accent" },
            }, { Corner(2) })
            Label({
                Text = v, TextSize = 13, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -16, 1, 0),
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
            })
            local setHover = SpringMotor(1, btn, "BackgroundTransparency", 10)
            local setPill = Motor(0, function(h) pill.Size = UDim2.fromOffset(3, h) end, 10).Set
            local sel = false
            local o = { Btn = btn }
            function o.setSel(s)
                sel = s
                setPill(s and 14 or 0)
                setHover(s and 0.89 or 1)
            end
            AddSignal(btn.MouseEnter, function() if not sel then setHover(0.92) end end)
            AddSignal(btn.MouseLeave, function() if not sel then setHover(1) end end)
            AddSignal(btn.MouseButton1Click, function() choose(v) end)
            buttons[v] = o
            o.setSel(isSel(v))
        end
        refreshDisplay()
    end
    build()

    if search then
        AddSignal(search:GetPropertyChangedSignal("Text"), function()
            local q = search.Text:lower()
            for v, o in pairs(buttons) do o.Btn.Visible = q == "" or v:lower():find(q, 1, true) ~= nil end
            if isOpen then Tween(holder, 0.15, { Size = UDim2.fromOffset(holder.Size.X.Offset, holderHeight()) }) end
        end)
    end

    AddSignal(E.Frame.MouseButton1Click, function()
        if isOpen then closeList() else openList() end
    end)
    AddSignal(UserInputService.InputBegan, function(input)
        if isOpen and isPointer(input) then
            local p = input.Position
            if not inside(holder, p) and not inside(E.Frame, p) then closeList() end
        end
    end)
    AddSignal(self.Page:GetPropertyChangedSignal("CanvasPosition"), closeList)

    function E:GetActiveValues()
        if multi then
            local out = {}
            for _, v in ipairs(values) do if self.Value[v] then table.insert(out, v) end end
            return out
        end
        return self.Value and { self.Value } or {}
    end
    function E:SetValue(v, silent)
        if multi then
            local map = {}
            if type(v) == "table" then
                for k, val in pairs(v) do
                    if type(k) == "number" then map[tostring(val)] = true elseif val then map[k] = true end
                end
            end
            local clean = {}
            for name in pairs(map) do if table.find(values, name) then clean[name] = true end end
            self.Value = clean
        else
            if v ~= nil and not table.find(values, v) then return end
            self.Value = v
        end
        paintAll()
        refreshDisplay()
        if not silent then self:_Fire(self.Value) end
    end
    function E:SetValues(newValues)
        values = {}
        for _, v in ipairs(newValues or {}) do table.insert(values, tostring(v)) end
        self.Values = values
        if multi then
            for name in pairs(self.Value) do if not table.find(values, name) then self.Value[name] = nil end end
        elseif self.Value and not table.find(values, self.Value) then
            self.Value = nil
        end
        build()
        if isOpen then Tween(holder, 0.15, { Size = UDim2.fromOffset(holder.Size.X.Offset, holderHeight()) }) end
    end
    E._onDestroy = function()
        Library.Window._closers[E] = nil
        holder:Destroy()
    end
    return register(E, idx)
end
Container.AddMultiDropdown = function(self, a, b)
    local idx, opts = parseArgs(a, b)
    opts.Multi = true
    if idx then return self:AddDropdown(idx, opts) end
    return self:AddDropdown(opts)
end

-- ------------------------------------------
-- Keybind
-- ------------------------------------------
local KeyModes = { "Toggle", "Hold", "Always" }

local function inputKeyName(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then return input.KeyCode.Name end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then return "MouseRight" end
    if input.UserInputType == Enum.UserInputType.MouseButton3 then return "MouseMiddle" end
    return nil
end

function Container:AddKeybind(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Keybind", opts.Description, 200, true)
    local def = opts.Default
    if typeof(def) == "EnumItem" then def = def.Name end
    E.Type, E.Callback, E.ChangedCallback = "Keybind", opts.Callback, opts.ChangedCallback
    E.Value, E.Mode, E.Toggled = def or "None", opts.Mode or "Toggle", false
    E._clicks = {}

    local right = New("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.X, Parent = E.Frame,
    }, { List(8, { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Right }) })
    local modeBtn = New("TextButton", {
        Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, TextSize = 12,
        LayoutOrder = 1, Visible = opts.ModeSelector ~= false, Parent = right, ThemeTag = { TextColor3 = "SubText" },
    })
    local keyBtn = New("TextButton", {
        Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0.9, TextSize = 12,
        LayoutOrder = 2, Parent = right, ThemeTag = { BackgroundColor3 = "Keybind", TextColor3 = "Text" },
    }, { Corner(4), Stroke("InElementBorder", 0.5), Pad(10, 0, 10, 0), New("UISizeConstraint", { MinSize = Vector2.new(54, 0) }) })

    local listening = false
    local function render()
        modeBtn.Text = E.Mode
        keyBtn.Text = listening and "..." or E.Value
    end
    render()

    function E:GetState()
        if self.Mode == "Always" then return true end
        return self.Toggled
    end
    function E:OnClick(fn)
        table.insert(self._clicks, fn)
        return self
    end
    function E:SetValue(key, mode, silent)
        if typeof(key) == "EnumItem" then key = key.Name end
        self.Value = key or "None"
        if mode then self.Mode = mode end
        render()
        if not silent then
            SafeCallback(self.ChangedCallback, self.Value)
            for _, fn in ipairs(self._listeners) do SafeCallback(fn, self.Value) end
        end
    end
    local function press(state)
        SafeCallback(E.Callback, state)
        for _, fn in ipairs(E._clicks) do SafeCallback(fn, state) end
    end

    AddSignal(keyBtn.MouseButton1Click, function()
        if listening then return end
        listening = true
        Library.Window._listening = true
        render()
    end)
    AddSignal(modeBtn.MouseButton1Click, function()
        local i = table.find(KeyModes, E.Mode) or 1
        E.Mode = KeyModes[(i % #KeyModes) + 1]
        E.Toggled = false
        render()
        SafeCallback(E.ChangedCallback, E.Value)
    end)
    AddSignal(UserInputService.InputBegan, function(input, gp)
        if listening then
            local name = inputKeyName(input)
            if name then
                listening = false
                task.defer(function() Library.Window._listening = false end)
                if name == "Escape" then render()
                elseif name == "Backspace" then E:SetValue("None")
                else E:SetValue(name) end
            end
            return
        end
        if gp or E.Value == "None" then return end
        if inputKeyName(input) == E.Value then
            if E.Mode == "Toggle" then
                E.Toggled = not E.Toggled
                press(E.Toggled)
            elseif E.Mode == "Hold" then
                E.Toggled = true
                press(true)
            else
                press(true)
            end
        end
    end)
    AddSignal(UserInputService.InputEnded, function(input)
        if E.Mode == "Hold" and E.Toggled and inputKeyName(input) == E.Value then
            E.Toggled = false
            press(false)
        end
    end)
    return register(E, idx)
end

-- ------------------------------------------
-- Dialog (dùng chung cho Window:Dialog và Colorpicker)
-- ------------------------------------------
function Library:_CreateDialog(title, width)
    local W = Library.Window
    assert(W, "Cần CreateWindow trước")
    local d = { Count = 0, _btns = {} }
    d.Tint = New("TextButton", {
        Name = "DialogTint", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1, ZIndex = 60, Parent = W.Root,
    }, { Corner(8) })
    local setTint = SpringMotor(1, d.Tint, "BackgroundTransparency", 8)
    local scale = New("UIScale", { Scale = 0.94 })
    local setScale = Motor(0.94, function(s) scale.Scale = s end, 9).Set
    d.Panel = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, width or 300, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Parent = d.Tint, ThemeTag = { BackgroundColor3 = "Dialog" },
    }, { Corner(8), Stroke("DialogBorder", 0), List(0), scale })
    d.Body = New("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1,
        Parent = d.Panel,
    }, { List(10), Pad(20, 20, 20, 20) })
    d.TitleLabel = Label({
        Text = tostring(title or ""), TextSize = 20, FontFace = F_SEMI, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = d.Body,
    })
    d.ButtonHolder = New("Frame", {
        Size = UDim2.new(1, 0, 0, 70), LayoutOrder = 2, Parent = d.Panel, ThemeTag = { BackgroundColor3 = "DialogHolder" },
    }, { Corner(8) })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), Parent = d.ButtonHolder, ThemeTag = { BackgroundColor3 = "DialogHolderLine" } })
    d.Row = New("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 32), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Parent = d.ButtonHolder,
    }, { List(10, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center }) })

    function d:Button(text, callback)
        self.Count = self.Count + 1
        local btn = New("TextButton", {
            Text = tostring(text), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = self.Count,
            Size = UDim2.new(1, 0, 1, 0), Parent = self.Row, ThemeTag = { BackgroundColor3 = "DialogButton", TextColor3 = "Text" },
        }, { Corner(4), Stroke("DialogButtonBorder", 0.65) })
        local hover = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = btn, ThemeTag = { BackgroundColor3 = "Hover" },
        }, { Corner(4) })
        local setH = SpringMotor(1, hover, "BackgroundTransparency", 10)
        AddSignal(btn.MouseEnter, function() setH(0.97) end)
        AddSignal(btn.MouseLeave, function() setH(1) end)
        AddSignal(btn.MouseButton1Down, function() setH(0.99) end)
        AddSignal(btn.MouseButton1Up, function() setH(0.97) end)
        AddSignal(btn.MouseButton1Click, function() if callback then callback() end end)
        table.insert(self._btns, btn)
        for _, b in ipairs(self._btns) do
            b.Size = UDim2.new(1 / self.Count, -(10 * (self.Count - 1)) / self.Count, 1, 0)
        end
        return btn
    end
    function d:Open()
        Library.DialogOpen = true
        setTint(0.6)
        setScale(1)
    end
    function d:Close()
        if self._closed then return end
        self._closed = true
        Library.DialogOpen = false
        setTint(1)
        setScale(0.94)
        task.delay(0.25, function() if self.Tint then self.Tint:Destroy() end end)
    end
    return d
end

-- ------------------------------------------
-- Colorpicker
-- ------------------------------------------
function Container:AddColorpicker(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Colorpicker", opts.Description, 74, true)
    E.Type, E.Callback = "Colorpicker", opts.Callback
    E.Value = opts.Default or Color3.fromRGB(96, 205, 255)
    E.HasTransparency = opts.Transparency ~= nil
    E.Transparency = opts.Transparency or 0

    local swatch = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(46, 22),
        BackgroundColor3 = E.Value, BackgroundTransparency = E.Transparency, Parent = E.Frame,
    }, { Corner(5), Stroke("InElementBorder", 0.2) })

    function E:SetValueRGB(c, t, silent)
        self.Value = c
        if t ~= nil then self.Transparency = t end
        swatch.BackgroundColor3 = c
        swatch.BackgroundTransparency = self.Transparency
        if not silent then self:_Fire(c, self.Transparency) end
    end
    function E:SetValue(v, t, silent)
        if typeof(v) == "table" then v = Color3.fromHSV(v[1] or 0, v[2] or 0, v[3] or 1) end
        if typeof(v) == "Color3" then self:SetValueRGB(v, t, silent) end
    end

    local function openPicker()
        if Library.DialogOpen then return end
        local d = Library:_CreateDialog(opts.Title or "Colorpicker", 320)
        local startColor, startTrans = E.Value, E.Transparency
        local h, s, v = E.Value:ToHSV()
        local trans = E.Transparency
        local cleanups = {}
        local y0 = E.HasTransparency and 192 or 162
        local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, y0 + 40), LayoutOrder = 2, Parent = d.Body })

        local map = New("Frame", { Size = UDim2.new(1, -32, 0, 150), Parent = holder }, { Corner(5) })
        New("Frame", { Size = UDim2.fromScale(1, 1), Parent = map }, {
            Corner(5), New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }),
        })
        New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = map }, {
            Corner(5), New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }),
        })
        local mapKnob = New("Frame", { Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Parent = map }, {
            Corner(6), New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
        })
        local hue = New("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(20, 150), Parent = holder }, {
            Corner(5),
            New("UIGradient", { Rotation = 90, Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, C(255, 0, 0)), ColorSequenceKeypoint.new(1 / 6, C(255, 255, 0)),
                ColorSequenceKeypoint.new(2 / 6, C(0, 255, 0)), ColorSequenceKeypoint.new(3 / 6, C(0, 255, 255)),
                ColorSequenceKeypoint.new(4 / 6, C(0, 0, 255)), ColorSequenceKeypoint.new(5 / 6, C(255, 0, 255)),
                ColorSequenceKeypoint.new(1, C(255, 0, 0)),
            }) }),
        })
        local hueKnob = New("Frame", { Size = UDim2.new(1, 6, 0, 6), AnchorPoint = Vector2.new(0.5, 0.5), Parent = hue }, {
            Corner(3), New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
        })
        local transBar, transKnob, transGrad
        if E.HasTransparency then
            transBar = New("Frame", { Position = UDim2.fromOffset(0, 162), Size = UDim2.new(1, 0, 0, 14), Parent = holder }, {
                Corner(5), New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }),
            })
            transKnob = New("Frame", { Size = UDim2.new(0, 6, 1, 6), AnchorPoint = Vector2.new(0.5, 0.5), Parent = transBar }, {
                Corner(3), New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
            })
        end

        local function mkInput(x, w, text)
            Label({ Text = text, TextSize = 11, Position = UDim2.fromOffset(x, y0), Size = UDim2.fromOffset(w, 12), Parent = holder, ThemeTag = { TextColor3 = "SubText" } })
            return New("TextBox", {
                Position = UDim2.fromOffset(x, y0 + 14), Size = UDim2.fromOffset(w, 24), TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Center, Parent = holder,
                ThemeTag = { BackgroundColor3 = "DialogInput", TextColor3 = "Text" },
            }, { Corner(4), Stroke("DialogInputLine", 0.6) })
        end
        local hexBox = mkInput(0, 100, "Hex")
        local rBox = mkInput(104, 52, "R")
        local gBox = mkInput(160, 52, "G")
        local bBox = mkInput(216, 52, "B")

        local function render()
            local c = Color3.fromHSV(h, s, v)
            map.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            mapKnob.Position = UDim2.new(s, 0, 1 - v, 0)
            hueKnob.Position = UDim2.new(0.5, 0, h, 0)
            if transBar then
                transBar.BackgroundColor3 = c
                transKnob.Position = UDim2.new(trans, 0, 0.5, 0)
            end
            hexBox.Text = toHex(c)
            rBox.Text = tostring(math.floor(c.R * 255 + 0.5))
            gBox.Text = tostring(math.floor(c.G * 255 + 0.5))
            bBox.Text = tostring(math.floor(c.B * 255 + 0.5))
            E:SetValueRGB(c, E.HasTransparency and trans or nil)
        end

        table.insert(cleanups, DragValue(map, function(p)
            s = math.clamp((p.X - map.AbsolutePosition.X) / math.max(map.AbsoluteSize.X, 1), 0, 1)
            v = 1 - math.clamp((p.Y - map.AbsolutePosition.Y) / math.max(map.AbsoluteSize.Y, 1), 0, 1)
            render()
        end))
        table.insert(cleanups, DragValue(hue, function(p)
            h = math.clamp((p.Y - hue.AbsolutePosition.Y) / math.max(hue.AbsoluteSize.Y, 1), 0, 1)
            render()
        end))
        if transBar then
            table.insert(cleanups, DragValue(transBar, function(p)
                trans = math.clamp((p.X - transBar.AbsolutePosition.X) / math.max(transBar.AbsoluteSize.X, 1), 0, 1)
                render()
            end))
        end
        hexBox.FocusLost:Connect(function()
            local c = fromHex(hexBox.Text)
            if c then h, s, v = c:ToHSV() end
            render()
        end)
        local function rgbChanged()
            local r, g, b2 = tonumber(rBox.Text), tonumber(gBox.Text), tonumber(bBox.Text)
            if r and g and b2 then
                h, s, v = C(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b2, 0, 255)):ToHSV()
            end
            render()
        end
        rBox.FocusLost:Connect(rgbChanged)
        gBox.FocusLost:Connect(rgbChanged)
        bBox.FocusLost:Connect(rgbChanged)

        local function finish()
            for _, fn in ipairs(cleanups) do fn() end
            d:Close()
        end
        d:Button(Library.Strings.Done, finish)
        d:Button(Library.Strings.Cancel, function()
            E:SetValueRGB(startColor, startTrans)
            finish()
        end)
        render()
        d:Open()
    end
    AddSignal(E.Frame.MouseButton1Click, openPicker)
    return register(E, idx)
end
Container.AddColorPicker = Container.AddColorpicker
Container.AddTextbox = Container.AddInput

-- ------------------------------------------
-- ProgressBar
-- ------------------------------------------
function Container:AddProgressBar(a, b)
    local idx, opts = parseArgs(a, b)
    local E = NewElement(self, opts.Title or "Progress", opts.Description, 200, false)
    E.Type, E.Value = "ProgressBar", math.clamp(opts.Default or 0, 0, 100)
    local pct = Label({
        Text = "", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 20), Parent = E.Frame, ThemeTag = { TextColor3 = "SubText" },
    })
    local rail = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -56, 0.5, 0), Size = UDim2.fromOffset(130, 6),
        BackgroundTransparency = 0.6, Parent = E.Frame, ThemeTag = { BackgroundColor3 = "SliderRail" },
    }, { Corner(3) })
    local fill = New("Frame", { Size = UDim2.fromScale(0, 1), Parent = rail, ThemeTag = { BackgroundColor3 = "Accent" } }, { Corner(3) })
    local setP = Motor(E.Value, function(p)
        fill.Size = UDim2.fromScale(math.clamp(p / 100, 0, 1), 1)
        pct.Text = math.floor(p + 0.5) .. "%"
    end, 6).Set
    function E:SetValue(v)
        self.Value = math.clamp(tonumber(v) or 0, 0, 100)
        setP(self.Value)
    end
    return register(E, idx)
end

-- ==========================================
-- NOTIFY
-- ==========================================
function Library:Notify(cfg)
    local holder = Library.NotifHolder
    if not holder or Library.Unloaded then return end
    cfg = cfg or {}
    local colorKey = ({ Info = "Accent", Success = "Success", Warning = "Warning", Error = "Error" })[cfg.Type or "Info"] or "Accent"

    local outer = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = holder })
    local inner = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(350, 0), Parent = outer,
        ThemeTag = { BackgroundColor3 = "Dialog" },
    }, { Corner(8), Stroke("DialogBorder", 0) })
    local content = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = inner }, { List(4), Pad(14, 12, 34, 16) })
    Label({ Text = tostring(cfg.Title or "Thông báo"), TextSize = 14, FontFace = F_SEMI, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = content })
    if cfg.Content and cfg.Content ~= "" then
        Label({ Text = tostring(cfg.Content), TextSize = 13, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = content })
    end
    if cfg.SubContent and cfg.SubContent ~= "" then
        Label({ Text = tostring(cfg.SubContent), TextSize = 12, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Parent = content, ThemeTag = { TextColor3 = "SubText" } })
    end
    local closeBtn = New("TextButton", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), Parent = inner,
    })
    New("ImageLabel", {
        Image = "rbxassetid://9886659671", Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Parent = closeBtn, ThemeTag = { ImageColor3 = "SubText" },
    })
    local bar = New("Frame", {
        Size = UDim2.new(1, -16, 0, 2), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), BackgroundTransparency = 1, Parent = inner,
    }, { Corner(1) })
    local fill = New("Frame", { Size = UDim2.fromScale(1, 1), Parent = bar, ThemeTag = { BackgroundColor3 = colorKey } }, { Corner(1) })

    local setX = Motor(350, function(x) inner.Position = UDim2.fromOffset(x, 0) end, 5).Set
    setX(0)
    local closed = false
    local function close()
        if closed then return end
        closed = true
        setX(350)
        task.delay(0.4, function() outer:Destroy() end)
    end
    AddSignal(closeBtn.MouseButton1Click, close)
    if cfg.Duration then
        bar.BackgroundTransparency = 0.8
        bar.BackgroundColor3 = Theme.SubText
        Tween(fill, cfg.Duration, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
        task.delay(cfg.Duration, close)
    else
        bar.Visible = false
    end
    return { Close = close }
end

-- ==========================================
-- WINDOW
-- ==========================================
local Window = {}
Window.__index = Window

function Library:ToggleAcrylic(v)
    local W = Library.Window
    if W and Library.UseAcrylic and W.AcrylicPaint.Model then
        Library.Acrylic = v
        W.AcrylicPaint.Model.Transparency = v and 0.98 or 1
        if v then Acrylic.Enable() else Acrylic.Disable() end
    end
end

function Library:ToggleTransparency(v)
    Library.Transparency = v
    local W = Library.Window
    if W then W.AcrylicPaint.Background.BackgroundTransparency = v and 0.45 or 0 end
end

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    assert(cfg.Title, "Window - Missing Title")
    if Library.Window then
        warn("[UltimateUI] Chỉ được tạo 1 window.")
        return Library.Window
    end

    Library.MinimizeKey = cfg.MinimizeKey or Library.MinimizeKey
    Library.UseAcrylic = cfg.Acrylic ~= false
    if Library.UseAcrylic then Acrylic.Init() end
    Library.Acrylic = Library.UseAcrylic
    Library:SetTheme(cfg.Theme or "Dark", true)

    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local want = cfg.Size
    local size
    if typeof(want) == "UDim2" then size = Vector2.new(want.X.Offset, want.Y.Offset)
    elseif typeof(want) == "Vector2" then size = want
    else size = Vector2.new(580, 460) end
    local minV = Vector2.new(math.min(420, vp.X - 20), math.min(300, vp.Y - 20))
    size = Vector2.new(
        math.clamp(size.X, minV.X, math.max(minV.X, vp.X - 20)),
        math.clamp(size.Y, minV.Y, math.max(minV.Y, vp.Y - 20))
    )
    local tabWidth = cfg.TabWidth or (size.X < 520 and 130 or 160)

    local parentGui
    if typeof(gethui) == "function" then
        local ok, ui = pcall(gethui)
        if ok then parentGui = ui end
    end
    parentGui = cfg.Parent or parentGui or LocalPlayer:WaitForChild("PlayerGui")
    local old = parentGui:FindFirstChild("UltimateUI")
    if old then old:Destroy() end
    local gui = New("ScreenGui", { Name = "UltimateUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, Parent = parentGui })

    local W = setmetatable({
        Gui = gui, Tabs = {}, TabCount = 0, Size = size, Minimized = false, Maximized = false, Hidden = false,
        _closers = {}, _listening = false, _cfg = cfg,
    }, Window)

    W.AcrylicPaint = AcrylicPaint()
    W.Root = New("Frame", {
        Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromOffset(size.X, size.Y),
        Position = UDim2.new(0.5, -size.X / 2, 0.5, -size.Y / 2), Parent = gui,
    }, { W.AcrylicPaint.Frame })
    W.AcrylicPaint.AddParent(W.Root)
    local root = W.Root

    -- Title bar
    W.TitleBar = New("Frame", { Name = "TitleBar", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), Parent = root })
    local titleRow = New("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -130, 1, 0), Parent = W.TitleBar,
    }, { List(6, { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center }) })
    W.TitleLabel = Label({ Text = cfg.Title, TextSize = 13, FontFace = F_MED, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, Parent = titleRow })
    W.SubTitleLabel = Label({
        Text = cfg.SubTitle or "", TextSize = 12, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
        Visible = cfg.SubTitle ~= nil, LayoutOrder = 2, Parent = titleRow, ThemeTag = { TextColor3 = "SubText" },
    })
    New("Frame", {
        Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 1), Parent = root, ThemeTag = { BackgroundColor3 = "TitleBarLine" },
    })

    local function titleButton(icon, order, cb)
        local btn = New("TextButton", {
            Size = UDim2.new(0, 34, 1, -10), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(8 + (order - 1) * 36), 0.5, 0),
            BackgroundTransparency = 1, Parent = W.TitleBar, ThemeTag = { BackgroundColor3 = "Hover" },
        }, { Corner(5) })
        local img = New("ImageLabel", {
            Image = icon, Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Parent = btn, ThemeTag = { ImageColor3 = "Text" },
        })
        local setH = SpringMotor(1, btn, "BackgroundTransparency", 10)
        AddSignal(btn.MouseEnter, function() setH(0.94) end)
        AddSignal(btn.MouseLeave, function() setH(1) end)
        AddSignal(btn.MouseButton1Click, cb)
        return btn, img
    end
    local ICON_CLOSE, ICON_MIN = "rbxassetid://9886659671", "rbxassetid://9886659276"
    local ICON_MAX, ICON_RESTORE = "rbxassetid://9886659406", "rbxassetid://9886659001"
    titleButton(ICON_CLOSE, 1, function()
        W:Dialog({
            Title = Library.Strings.Close, Content = Library.Strings.CloseConfirm,
            Buttons = { { Title = Library.Strings.Yes, Callback = function() Library:Destroy() end }, { Title = Library.Strings.No } },
        })
    end)
    local _, maxImg = titleButton(ICON_MAX, 2, function() W:Maximize() end)
    titleButton(ICON_MIN, 3, function() W:Minimize() end)
    W._maxImg, W._iconMax, W._iconRestore = maxImg, ICON_MAX, ICON_RESTORE

    -- Sidebar
    W.TabArea = New("Frame", {
        Name = "TabArea", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(12, 52),
        Size = UDim2.new(0, tabWidth, 1, -64), Parent = root,
    })
    W.TabHolder = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = W.TabArea,
    }, { List(4) })
    W.Selector = New("Frame", {
        Size = UDim2.fromOffset(3, 16), Position = UDim2.fromOffset(1, 9), Visible = false, Parent = W.TabArea,
        ThemeTag = { BackgroundColor3 = "Accent" },
    }, { Corner(2) })
    W._selMotor = Motor(9, function(y) W.Selector.Position = UDim2.fromOffset(1, y) end, 8)
    AddSignal(W.TabHolder:GetPropertyChangedSignal("CanvasPosition"), function()
        local t = W.SelectedTab
        if t then W._selMotor.Set((t.Index - 1) * 38 + 9 - W.TabHolder.CanvasPosition.Y, true) end
    end)

    -- Content
    local cx = tabWidth + 26
    W.TabTitle = Label({
        Text = "", TextSize = 28, FontFace = F_SEMI, Position = UDim2.fromOffset(cx, 48), Size = UDim2.new(1, -(cx + 12), 0, 34),
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = root,
    })
    W.Containers = New("Frame", {
        Name = "Containers", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(cx, 90),
        Size = UDim2.new(1, -(cx + 12), 1, -102), Parent = root,
    })
    W._pageMotor = Motor(0, function(y)
        local t = W.SelectedTab
        if t then t.Page.Position = UDim2.fromOffset(0, y) end
    end, 7)

    -- Resize grip
    W.Grip = New("TextButton", { Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -20, 1, -20), BackgroundTransparency = 1, ZIndex = 10, Parent = root })
    Label({
        Text = "◢", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.6, Size = UDim2.fromScale(1, 1),
        Parent = W.Grip, ThemeTag = { TextColor3 = "SubText" },
    })

    -- Notifications
    Library.NotifHolder = New("Frame", {
        Name = "Notifications", BackgroundTransparency = 1, Size = UDim2.new(0, 320, 1, -20), Position = UDim2.new(1, -330, 0, 10), Parent = gui,
    }, { List(8, { VerticalAlignment = Enum.VerticalAlignment.Bottom }) })

    -- Kéo cửa sổ
    do
        local dragging, dInput, dStart, startPos = false, nil, nil, nil
        AddSignal(W.TitleBar.InputBegan, function(input)
            if isPointer(input) and not W.Maximized then
                dragging, dInput, dStart, startPos = true, input, input.Position, root.Position
            end
        end)
        AddSignal(UserInputService.InputChanged, function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dInput) then
                local delta = input.Position - dStart
                root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
        AddSignal(UserInputService.InputEnded, function(input)
            if dragging and (input == dInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
                dragging = false
                W:CloseOverlays()
            end
        end)
    end

    -- Resize
    do
        local resizing, rInput, rStart, startSize = false, nil, nil, nil
        AddSignal(W.Grip.InputBegan, function(input)
            if isPointer(input) and not W.Minimized and not W.Maximized then
                resizing, rInput, rStart, startSize = true, input, input.Position, W.Size
            end
        end)
        AddSignal(UserInputService.InputChanged, function(input)
            if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input == rInput) then
                local d = input.Position - rStart
                local v = gui.AbsoluteSize
                local w = math.clamp(startSize.X + d.X, minV.X, math.max(minV.X, v.X - 20))
                local h = math.clamp(startSize.Y + d.Y, minV.Y, math.max(minV.Y, v.Y - 20))
                W.Size = Vector2.new(w, h)
                root.Size = UDim2.fromOffset(w, h)
            end
        end)
        AddSignal(UserInputService.InputEnded, function(input)
            if resizing and (input == rInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
                resizing = false
                W:CloseOverlays()
            end
        end)
    end

    -- Phím ẩn/hiện
    AddSignal(UserInputService.InputBegan, function(input, gp)
        if gp or W._listening or Library.Unloaded then return end
        if input.KeyCode == Library.MinimizeKey and input.UserInputType == Enum.UserInputType.Keyboard then
            W:Toggle()
        end
    end)

    Library.Window = W
    genv.UltimateUI = Library
    return W
end

function Window:CloseOverlays(except)
    for el, fn in pairs(self._closers) do
        if el ~= except then pcall(fn) end
    end
end

function Window:Toggle(v)
    if v == nil then v = self.Hidden end
    self.Hidden = not v
    self.Root.Visible = v
    if not v then self:CloseOverlays() end
end

function Window:SetTitle(t) self.TitleLabel.Text = tostring(t) end
function Window:SetSubTitle(t)
    self.SubTitleLabel.Text = tostring(t or "")
    self.SubTitleLabel.Visible = (t or "") ~= ""
end

function Window:Minimize(v)
    if v == nil then v = not self.Minimized end
    if v == self.Minimized then return end
    self.Minimized = v
    self:CloseOverlays()
    if v then
        self._fullSize = self.Size
        Tween(self.Root, 0.25, { Size = UDim2.fromOffset(self.Root.Size.X.Offset, 41) })
        self.Grip.Visible = false
        task.delay(0.15, function()
            if self.Minimized then
                self.TabArea.Visible, self.TabTitle.Visible, self.Containers.Visible = false, false, false
            end
        end)
    else
        self.TabArea.Visible, self.TabTitle.Visible, self.Containers.Visible = true, true, true
        self.Grip.Visible = not self.Maximized
        Tween(self.Root, 0.25, { Size = UDim2.fromOffset(self.Size.X, self.Size.Y) })
    end
end

function Window:Maximize(v)
    if v == nil then v = not self.Maximized end
    if v == self.Maximized then return end
    if self.Minimized then self:Minimize(false) end
    self:CloseOverlays()
    self.Maximized = v
    if v then
        self._restore = { size = self.Size, pos = self.Root.Position }
        local ss = self.Gui.AbsoluteSize
        self.Size = Vector2.new(ss.X - 20, ss.Y - 20)
        Tween(self.Root, 0.25, { Size = UDim2.fromOffset(self.Size.X, self.Size.Y), Position = UDim2.fromOffset(10, 10) })
        self._maxImg.Image = self._iconRestore
        self.Grip.Visible = false
    else
        local r = self._restore
        if r then
            self.Size = r.size
            Tween(self.Root, 0.25, { Size = UDim2.fromOffset(r.size.X, r.size.Y), Position = r.pos })
        end
        self._maxImg.Image = self._iconMax
        self.Grip.Visible = true
    end
end

function Window:Dialog(cfg)
    cfg = cfg or {}
    local d = Library:_CreateDialog(cfg.Title or "", cfg.Width or 300)
    if cfg.Content and cfg.Content ~= "" then
        Label({
            Text = tostring(cfg.Content), TextSize = 14, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = d.Body, ThemeTag = { TextColor3 = "SubText" },
        })
    end
    for _, b in ipairs(cfg.Buttons or { { Title = "OK" } }) do
        d:Button(b.Title or "OK", function()
            SafeCallback(b.Callback)
            d:Close()
        end)
    end
    d:Open()
    return d
end

-- ------------------------------------------
-- Tabs
-- ------------------------------------------
function Window:AddTab(cfg)
    if type(cfg) == "string" then cfg = { Title = cfg } end
    cfg = cfg or {}
    local W = self
    W.TabCount = W.TabCount + 1
    local index = W.TabCount
    local tab = setmetatable({ Window = W, Index = index, Name = cfg.Title or "Tab", _order = 0, Selected = false }, Container)

    local icon = Library:GetIcon(cfg.Icon)
    tab.Frame = New("TextButton", {
        Name = "Tab", Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = index, Parent = W.TabHolder,
        ThemeTag = { BackgroundColor3 = "Tab" },
    }, { Corner(6) })
    if icon then
        New("ImageLabel", {
            Image = icon, Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
            Parent = tab.Frame, ThemeTag = { ImageColor3 = "Text" },
        })
    end
    Label({
        Text = tab.Name, TextSize = 13, Position = UDim2.fromOffset(icon and 36 or 14, 0), Size = UDim2.new(1, -(icon and 42 or 20), 1, 0),
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = tab.Frame,
    })
    local setHover = SpringMotor(1, tab.Frame, "BackgroundTransparency", 9)
    tab._setHover = setHover
    AddSignal(tab.Frame.MouseEnter, function() if not tab.Selected then setHover(0.92) end end)
    AddSignal(tab.Frame.MouseLeave, function() if not tab.Selected then setHover(1) end end)
    AddSignal(tab.Frame.MouseButton1Click, function() W:SelectTab(tab) end)

    tab.Page = New("ScrollingFrame", {
        Name = tab.Name, Size = UDim2.fromScale(1, 1), Visible = false, ScrollBarThickness = 3, ScrollBarImageTransparency = 0.9,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = W.Containers,
        ThemeTag = { ScrollBarImageColor3 = "SubText" },
    }, { List(6), Pad(0, 0, 6, 2) })
    tab.Content = tab.Page

    W.Tabs[index] = tab
    if index == 1 then W:SelectTab(tab) end
    return tab
end

function Window:SelectTab(t)
    local tab = type(t) == "number" and self.Tabs[t] or t
    if not tab or self.SelectedTab == tab then return end
    self:CloseOverlays()
    local prev = self.SelectedTab
    if prev then
        prev.Selected = false
        prev.Page.Visible = false
        prev._setHover(1)
    end
    self.SelectedTab = tab
    tab.Selected = true
    tab._setHover(0.89)
    self.TabTitle.Text = tab.Name
    self.Selector.Visible = true
    self._selMotor.Set((tab.Index - 1) * 38 + 9 - self.TabHolder.CanvasPosition.Y, prev == nil)
    tab.Page.Visible = true
    self._pageMotor.Set(14, true)
    self._pageMotor.Set(0)
end

-- ==========================================
-- DESTROY
-- ==========================================
local UnloadCallbacks = {}
function Library:OnUnload(fn) table.insert(UnloadCallbacks, fn) end

function Library:Destroy()
    if Library.Unloaded then return end
    Library.Unloaded = true
    for _, fn in ipairs(UnloadCallbacks) do pcall(fn) end
    local W = Library.Window
    if W then
        if W.AcrylicPaint and W.AcrylicPaint.Model then W.AcrylicPaint.Model:Destroy() end
        Acrylic.Destroy()
        if W.Gui then W.Gui:Destroy() end
    end
    for _, c in ipairs(Signals) do pcall(function() c:Disconnect() end) end
    Signals = {}
    Motors = {}
    if MotorConn then MotorConn:Disconnect() MotorConn = nil end
    Library.Window = nil
    Library.NotifHolder = nil
    Library.Options = {}
    if genv.UltimateUI == Library then genv.UltimateUI = nil end
end

-- ==========================================
-- INTERFACE MANAGER (theme / acrylic / phím ẩn hiện)
-- ==========================================
local InterfaceManager = {
    Folder = "UltimateUI",
    Settings = { Theme = "Dark", Acrylic = true, Transparency = true, MenuKeybind = "LeftControl" },
}

function InterfaceManager:SetLibrary(lib) self.Library = lib or Library end
function InterfaceManager:SetFolder(folder)
    self.Folder = folder
    if hasFS and FS.isfolder and FS.makefolder and not FS.isfolder(folder) then pcall(FS.makefolder, folder) end
    self:LoadSettings()
end
function InterfaceManager:SaveSettings()
    if not hasFS then return end
    pcall(function()
        if FS.isfolder and FS.makefolder and not FS.isfolder(self.Folder) then FS.makefolder(self.Folder) end
        FS.write(self.Folder .. "/options.json", HttpService:JSONEncode(self.Settings))
    end)
end
function InterfaceManager:LoadSettings()
    if not hasFS then return end
    local path = self.Folder .. "/options.json"
    if FS.isfile(path) then
        local ok, data = pcall(function() return HttpService:JSONDecode(FS.read(path)) end)
        if ok and type(data) == "table" then
            for k, v in pairs(data) do self.Settings[k] = v end
        end
    end
end
function InterfaceManager:BuildInterfaceSection(tab)
    local lib = self.Library or Library
    local s = self.Settings
    self:LoadSettings()
    lib:SetTheme(s.Theme)
    lib:ToggleTransparency(s.Transparency)
    if Library.UseAcrylic then lib:ToggleAcrylic(s.Acrylic) end
    local key = Enum.KeyCode[s.MenuKeybind]
    if key then lib.MinimizeKey = key end

    local section = tab:AddSection("Interface")
    section:AddDropdown("InterfaceTheme", {
        Title = "Theme", Description = "Đổi màu giao diện", Values = lib.Themes, Default = s.Theme,
        Callback = function(v) lib:SetTheme(v); s.Theme = v; self:SaveSettings() end,
    })
    if Library.UseAcrylic then
        section:AddToggle("AcrylicToggle", {
            Title = "Acrylic", Description = "Làm mờ nền phía sau cửa sổ", Default = s.Acrylic,
            Callback = function(v) lib:ToggleAcrylic(v); s.Acrylic = v; self:SaveSettings() end,
        })
    end
    section:AddToggle("TransparentToggle", {
        Title = "Transparency", Description = "Làm cửa sổ trong suốt", Default = s.Transparency,
        Callback = function(v) lib:ToggleTransparency(v); s.Transparency = v; self:SaveSettings() end,
    })
    section:AddKeybind("MenuKeybind", {
        Title = "Minimize Bind", Default = s.MenuKeybind, Mode = "Always", ModeSelector = false,
        ChangedCallback = function(v)
            local k = Enum.KeyCode[v]
            if k then lib.MinimizeKey = k end
            s.MenuKeybind = v
            self:SaveSettings()
        end,
    })
    return section
end

-- ==========================================
-- SAVE MANAGER (config)
-- ==========================================
local SaveManager = { Folder = "UltimateUI", Ignore = {} }

SaveManager.Parser = {
    Toggle = {
        Save = function(idx, o) return { type = "Toggle", idx = idx, value = o.Value } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o then o:SetValue(d.value) end end,
    },
    Slider = {
        Save = function(idx, o) return { type = "Slider", idx = idx, value = tostring(o.Value) } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o then o:SetValue(tonumber(d.value)) end end,
    },
    Dropdown = {
        Save = function(idx, o) return { type = "Dropdown", idx = idx, value = o.Value, multi = o.Multi } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o then o:SetValue(d.value) end end,
    },
    Colorpicker = {
        Save = function(idx, o) return { type = "Colorpicker", idx = idx, value = toHex(o.Value), transparency = o.Transparency } end,
        Load = function(idx, d)
            local o = Library.Options[idx]
            local c = fromHex(d.value)
            if o and c then o:SetValueRGB(c, d.transparency) end
        end,
    },
    Keybind = {
        Save = function(idx, o) return { type = "Keybind", idx = idx, mode = o.Mode, key = o.Value } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o then o:SetValue(d.key, d.mode) end end,
    },
    Input = {
        Save = function(idx, o) return { type = "Input", idx = idx, text = o.Value } end,
        Load = function(idx, d) local o = Library.Options[idx]; if o and type(d.text) == "string" then o:SetValue(d.text) end end,
    },
}

function SaveManager:SetLibrary(lib) self.Library = lib or Library end
function SaveManager:SetIgnoreIndexes(list)
    for _, k in ipairs(list) do self.Ignore[k] = true end
end
function SaveManager:IgnoreThemeSettings()
    self:SetIgnoreIndexes({ "InterfaceTheme", "AcrylicToggle", "TransparentToggle", "MenuKeybind" })
end
function SaveManager:SetFolder(folder)
    self.Folder = folder
    if hasFS and FS.isfolder and FS.makefolder then
        pcall(function()
            if not FS.isfolder(folder) then FS.makefolder(folder) end
            if not FS.isfolder(folder .. "/settings") then FS.makefolder(folder .. "/settings") end
        end)
    end
end
function SaveManager:_Path(name) return self.Folder .. "/settings/" .. name .. ".json" end

function SaveManager:Save(name)
    if not hasFS then return false, "Executor không hỗ trợ ghi file" end
    if not name or name:gsub(" ", "") == "" then return false, "Tên cấu hình trống" end
    local data = { objects = {} }
    for idx, o in pairs(Library.Options) do
        local parser = self.Parser[o.Type]
        if parser and not self.Ignore[idx] then table.insert(data.objects, parser.Save(idx, o)) end
    end
    local ok, enc = pcall(HttpService.JSONEncode, HttpService, data)
    if not ok then return false, "Lỗi mã hoá JSON" end
    local ok2, err = pcall(function() FS.write(self:_Path(name), enc) end)
    if not ok2 then return false, tostring(err) end
    return true
end

function SaveManager:Load(name)
    if not hasFS then return false, "Executor không hỗ trợ đọc file" end
    if not name then return false, "Chưa chọn cấu hình" end
    local path = self:_Path(name)
    if not FS.isfile(path) then return false, "Không tìm thấy file cấu hình" end
    local ok, data = pcall(function() return HttpService:JSONDecode(FS.read(path)) end)
    if not ok or type(data) ~= "table" then return false, "File cấu hình bị lỗi" end
    for _, opt in ipairs(data.objects or {}) do
        local parser = self.Parser[opt.type]
        if parser and not self.Ignore[opt.idx] then pcall(parser.Load, opt.idx, opt) end
    end
    return true
end

function SaveManager:RefreshConfigList()
    local out = {}
    if hasFS and FS.list and FS.isfolder and FS.isfolder(self.Folder .. "/settings") then
        local ok, files = pcall(FS.list, self.Folder .. "/settings")
        if ok then
            for _, f in ipairs(files) do
                local n = tostring(f):match("([^/\\]+)%.json$")
                if n then table.insert(out, n) end
            end
        end
    end
    table.sort(out)
    return out
end

function SaveManager:LoadAutoloadConfig()
    if not hasFS then return end
    local path = self.Folder .. "/settings/autoload.txt"
    if FS.isfile(path) then
        local name = FS.read(path)
        local ok, err = self:Load(name)
        if not ok then
            Library:Notify({ Title = "Interface", Content = "Config loader", SubContent = "Không tải được autoload: " .. tostring(err), Duration = 7, Type = "Error" })
        else
            Library:Notify({ Title = "Interface", Content = "Config loader", SubContent = string.format("Đã tự động tải cấu hình %q", name), Duration = 5, Type = "Success" })
        end
    end
end

function SaveManager:BuildConfigSection(tab)
    local section = tab:AddSection("Configuration")
    local function note(msg, kind)
        Library:Notify({ Title = "Interface", Content = "Config loader", SubContent = msg, Duration = 5, Type = kind })
    end
    section:AddInput("SaveManager_ConfigName", { Title = "Tên cấu hình" })
    section:AddDropdown("SaveManager_ConfigList", { Title = "Danh sách cấu hình", Values = self:RefreshConfigList(), AllowNull = true })

    section:AddButton({ Title = "Tạo cấu hình", Callback = function()
        local name = Library.Options.SaveManager_ConfigName.Value
        local ok, err = self:Save(name)
        if ok then
            note(string.format("Đã tạo %q", name), "Success")
            Library.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
            Library.Options.SaveManager_ConfigList:SetValue(name)
        else
            note("Lỗi: " .. tostring(err), "Error")
        end
    end })
    section:AddButton({ Title = "Tải cấu hình", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        local ok, err = self:Load(name)
        if ok then note(string.format("Đã tải %q", name), "Success") else note("Lỗi: " .. tostring(err), "Error") end
    end })
    section:AddButton({ Title = "Ghi đè cấu hình", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        local ok, err = self:Save(name)
        if ok then note(string.format("Đã ghi đè %q", name), "Success") else note("Lỗi: " .. tostring(err), "Error") end
    end })
    section:AddButton({ Title = "Làm mới danh sách", Callback = function()
        Library.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
        Library.Options.SaveManager_ConfigList:SetValue(nil)
    end })
    local autoLabel = section:AddLabel("Autoload hiện tại: chưa đặt")
    if hasFS and FS.isfile(self.Folder .. "/settings/autoload.txt") then
        autoLabel:SetText("Autoload hiện tại: " .. FS.read(self.Folder .. "/settings/autoload.txt"))
    end
    section:AddButton({ Title = "Đặt làm autoload", Callback = function()
        local name = Library.Options.SaveManager_ConfigList.Value
        if not name or not hasFS then note("Chưa chọn cấu hình", "Warning") return end
        FS.write(self.Folder .. "/settings/autoload.txt", name)
        autoLabel:SetText("Autoload hiện tại: " .. name)
        note(string.format("Đã đặt %q làm autoload", name), "Success")
    end })
    if not hasFS then section:AddLabel("⚠ Executor không hỗ trợ ghi/đọc file, config sẽ không hoạt động.") end
    self:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName" })
    return section
end

Library.SaveManager = SaveManager
Library.InterfaceManager = InterfaceManager

return Library
