--[[
    ULTIMATE UI LIBRARY (V6)
    Nâng cấp toàn diện từ V5

    MỚI:
      • Hệ thống Theme (Midnight / Ocean / Rose / Emerald / Light), đổi live + đổi Accent live
      • API dạng bảng (opts) + Tab object: tab:AddToggle({...})
      • Flags + Config System (Save / Load / Delete / AutoSave) có serialize Color3 & KeyCode
      • Search bar lọc element trong tab, Description cho mọi element
      • Slider (Increment, Suffix, nhập số trực tiếp), Dropdown (Single/Multi, Search, SetOptions, cuộn)
      • ColorPicker sửa lỗi (SV map + Hue + Hex), Keybind (Esc huỷ, Backspace xoá)
      • Notification dạng stack có Type + thanh thời gian, Dialog nhiều nút
      • Kéo thả, Resize, Minimize, phím ẩn/hiện UI, nút nổi cho mobile
      • Dọn dẹp connection khi Destroy, tự chọn parent an toàn (gethui)
      • Window:BuildSettingsTab() tạo sẵn tab cài đặt (theme, accent, keybind, config)
--]]

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local Library = {}
Library.__index = Library
Library.Version = "6.0"

local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = Tab

-- ==========================================
-- FILE SYSTEM (chỉ có trên executor)
-- ==========================================
local FS = {
    write = writefile, read = readfile, isfile = isfile,
    isfolder = isfolder, makefolder = makefolder,
    list = listfiles, delete = delfile,
}
local hasFS = FS.write ~= nil and FS.read ~= nil and FS.isfile ~= nil

-- ==========================================
-- THEMES
-- ==========================================
local function makeTheme(t)
    t.Success = Color3.fromRGB(74, 222, 128)
    t.Warning = Color3.fromRGB(251, 191, 36)
    t.Error = Color3.fromRGB(248, 113, 113)
    return t
end

Library.Themes = {
    Midnight = makeTheme({
        Background = Color3.fromRGB(18, 18, 22), Surface = Color3.fromRGB(26, 26, 32),
        SurfaceHover = Color3.fromRGB(36, 36, 44), SurfaceActive = Color3.fromRGB(45, 45, 55),
        Accent = Color3.fromRGB(138, 43, 226), Text = Color3.fromRGB(240, 240, 245),
        TextDim = Color3.fromRGB(120, 120, 135), Stroke = Color3.fromRGB(48, 48, 58),
    }),
    Ocean = makeTheme({
        Background = Color3.fromRGB(12, 18, 28), Surface = Color3.fromRGB(18, 27, 41),
        SurfaceHover = Color3.fromRGB(26, 38, 57), SurfaceActive = Color3.fromRGB(34, 50, 74),
        Accent = Color3.fromRGB(56, 189, 248), Text = Color3.fromRGB(235, 243, 250),
        TextDim = Color3.fromRGB(113, 135, 160), Stroke = Color3.fromRGB(36, 52, 74),
    }),
    Rose = makeTheme({
        Background = Color3.fromRGB(24, 16, 20), Surface = Color3.fromRGB(34, 24, 29),
        SurfaceHover = Color3.fromRGB(46, 33, 39), SurfaceActive = Color3.fromRGB(60, 43, 51),
        Accent = Color3.fromRGB(244, 63, 94), Text = Color3.fromRGB(250, 240, 243),
        TextDim = Color3.fromRGB(150, 120, 130), Stroke = Color3.fromRGB(62, 45, 52),
    }),
    Emerald = makeTheme({
        Background = Color3.fromRGB(14, 20, 18), Surface = Color3.fromRGB(21, 30, 27),
        SurfaceHover = Color3.fromRGB(30, 43, 38), SurfaceActive = Color3.fromRGB(39, 57, 50),
        Accent = Color3.fromRGB(16, 185, 129), Text = Color3.fromRGB(236, 248, 243),
        TextDim = Color3.fromRGB(116, 140, 130), Stroke = Color3.fromRGB(40, 58, 51),
    }),
    Light = makeTheme({
        Background = Color3.fromRGB(240, 241, 245), Surface = Color3.fromRGB(255, 255, 255),
        SurfaceHover = Color3.fromRGB(235, 236, 242), SurfaceActive = Color3.fromRGB(224, 226, 236),
        Accent = Color3.fromRGB(99, 102, 241), Text = Color3.fromRGB(24, 24, 32),
        TextDim = Color3.fromRGB(110, 114, 130), Stroke = Color3.fromRGB(215, 217, 226),
    }),
}

-- ==========================================
-- UTILS
-- ==========================================
local function Create(className, props, children)
    local inst = Instance.new(className)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else inst[k] = v end
    end
    for _, child in ipairs(children or {}) do child.Parent = inst end
    if parent then inst.Parent = parent end
    return inst
end

local function merge(defaults, props)
    for k, v in pairs(props or {}) do defaults[k] = v end
    return defaults
end

local function Frame(props, children)
    return Create("Frame", merge({ BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1) }, props), children)
end

local function Lbl(props, children)
    return Create("TextLabel", merge({
        BackgroundTransparency = 1, BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "", TextColor3 = Color3.new(1, 1, 1),
    }, props), children)
end

local function Btn(props, children)
    return Create("TextButton", merge({
        BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "",
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
    }, props), children)
end

local function Box(props, children)
    return Create("TextBox", merge({
        BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false,
        Text = "", TextColor3 = Color3.new(1, 1, 1),
    }, props), children)
end

local function Corner(r) return Create("UICorner", { CornerRadius = UDim.new(0, r) }) end

local function Pad(l, t, r, b)
    return Create("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0), PaddingBottom = UDim.new(0, b or 0),
    })
end

local function List(padding, extra)
    return Create("UIListLayout", merge({ Padding = UDim.new(0, padding or 0), SortOrder = Enum.SortOrder.LayoutOrder }, extra))
end

local function Tween(inst, time, props, style, dir)
    local tw = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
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

local function isPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function getSafeParent()
    if typeof(gethui) == "function" then
        local ok, ui = pcall(gethui)
        if ok and ui then return ui end
    end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function encode(v)
    local t = typeof(v)
    if t == "Color3" then return { __t = "Color3", r = v.R, g = v.G, b = v.B }
    elseif t == "EnumItem" then return { __t = "Enum", enum = tostring(v.EnumType), name = v.Name }
    elseif t == "table" then
        local out = {}
        for k, val in pairs(v) do out[k] = encode(val) end
        return out
    elseif t == "string" or t == "number" or t == "boolean" then return v end
    return nil
end

local function decode(v)
    if type(v) == "table" then
        if v.__t == "Color3" then return Color3.new(v.r, v.g, v.b) end
        if v.__t == "Enum" then
            local ok, e = pcall(function() return Enum[v.enum][v.name] end)
            return ok and e or nil
        end
        local out = {}
        for k, val in pairs(v) do out[k] = decode(val) end
        return out
    end
    return v
end

-- ==========================================
-- WINDOW: THEME / BIND / HELPERS
-- ==========================================
function Window:_Connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self._connections, c)
    return c
end

function Window:_Bind(inst, prop, key)
    local function apply() inst[prop] = self.Theme[key] end
    apply()
    table.insert(self._themeUpdaters, apply)
end

function Window:_OnTheme(fn)
    fn()
    table.insert(self._themeUpdaters, fn)
end

function Window:_Stroke(parent, key, thickness)
    local st = Create("UIStroke", { Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent })
    self:_Bind(st, "Color", key or "Stroke")
    return st
end

function Window:_RefreshTheme()
    for _, fn in ipairs(self._themeUpdaters) do pcall(fn) end
end

function Window:SetTheme(name)
    local preset = Library.Themes[name]
    if not preset then return false end
    self.ThemeName = name
    self.Theme = table.clone(preset)
    self:_RefreshTheme()
    return true
end

function Window:SetAccent(color)
    self.Theme.Accent = color
    self:_RefreshTheme()
end

function Window:_Hover(inst, normalKey, hoverKey)
    if not UserInputService.MouseEnabled then return end
    normalKey, hoverKey = normalKey or "Surface", hoverKey or "SurfaceHover"
    inst.MouseEnter:Connect(function() Tween(inst, 0.15, { BackgroundColor3 = self.Theme[hoverKey] }) end)
    inst.MouseLeave:Connect(function() Tween(inst, 0.15, { BackgroundColor3 = self.Theme[normalKey] }) end)
end

function Window:_Ripple(host, input)
    local rel = Vector2.new(input.Position.X - host.AbsolutePosition.X, input.Position.Y - host.AbsolutePosition.Y)
    local size = math.max(host.AbsoluteSize.X, host.AbsoluteSize.Y) * 2
    local circle = Frame({
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(rel.X, rel.Y), Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = self.Theme.Accent, BackgroundTransparency = 0.75, Parent = host,
    }, { Corner(999) })
    Tween(circle, 0.5, { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 })
    task.delay(0.55, function() circle:Destroy() end)
end

-- Kéo thả giá trị (slider, color picker...)
function Window:_Drag(obj, onUpdate)
    local dragging, dragInput, scroller = false, nil, nil
    obj.InputBegan:Connect(function(input)
        if isPointer(input) then
            dragging, dragInput = true, input
            scroller = obj:FindFirstAncestorWhichIsA("ScrollingFrame")
            if scroller then scroller.ScrollingEnabled = false end
            onUpdate(input.Position)
        end
    end)
    self:_Connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
            onUpdate(input.Position)
        end
    end)
    self:_Connect(UserInputService.InputEnded, function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if scroller then scroller.ScrollingEnabled = true end
        end
    end)
end

function Window:_MakeDraggable(frame, handle)
    local state = { Moved = 0 }
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    handle.InputBegan:Connect(function(input)
        if isPointer(input) then
            dragging, dragInput, dragStart, startPos = true, input, input.Position, frame.Position
            state.Moved = 0
        end
    end)
    self:_Connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
            local delta = input.Position - dragStart
            state.Moved = math.max(state.Moved, delta.Magnitude)
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    self:_Connect(UserInputService.InputEnded, function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then dragging = false end
    end)
    return state
end

-- ==========================================
-- CONFIG / FLAGS
-- ==========================================
function Window:_Element(opts, getValue, setValue)
    local flag = opts.Flag
    local listeners = {}
    local function fire(value)
        if flag then self.Flags[flag] = value end
        if opts.Callback then task.spawn(opts.Callback, value) end
        for _, fn in ipairs(listeners) do task.spawn(fn, value) end
        self:_QueueAutoSave()
    end
    if flag then
        self._flagSetters[flag] = setValue
        self.Flags[flag] = getValue()
    end
    if opts.FireOnInit then task.defer(function() fire(getValue()) end) end
    return fire, listeners
end

function Window:_ConfigPath(name)
    return string.format("%s/%s.json", self._folder, name)
end

function Window:SaveConfig(name)
    if not hasFS then return false, "Executor không hỗ trợ ghi file" end
    name = name or self._autoSaveName
    local ok, err = pcall(function()
        if FS.isfolder and FS.makefolder and not FS.isfolder(self._folder) then FS.makefolder(self._folder) end
        local data = {}
        for flag, value in pairs(self.Flags) do
            local e = encode(value)
            if e ~= nil then data[flag] = e end
        end
        FS.write(self:_ConfigPath(name), HttpService:JSONEncode(data))
    end)
    if ok then return true end
    return false, tostring(err)
end

function Window:LoadConfig(name)
    if not hasFS then return false, "Executor không hỗ trợ đọc file" end
    name = name or self._autoSaveName
    local path = self:_ConfigPath(name)
    if not FS.isfile(path) then return false, "Không tìm thấy cấu hình: " .. name end
    local ok, data = pcall(function() return HttpService:JSONDecode(FS.read(path)) end)
    if not ok or type(data) ~= "table" then return false, "File cấu hình bị lỗi" end

    local keys = {}
    for k in pairs(data) do table.insert(keys, k) end
    local function rank(k) return k == "_ui_theme" and 0 or 1 end
    table.sort(keys, function(a, b)
        local ra, rb = rank(a), rank(b)
        if ra ~= rb then return ra < rb end
        return a < b
    end)

    self._loading = true
    for _, flag in ipairs(keys) do
        local setter = self._flagSetters[flag]
        if setter then pcall(setter, decode(data[flag])) end
    end
    self._loading = false
    return true
end

function Window:DeleteConfig(name)
    if not hasFS or not FS.delete then return false, "Executor không hỗ trợ xoá file" end
    local path = self:_ConfigPath(name)
    if not FS.isfile(path) then return false, "Không tìm thấy cấu hình" end
    local ok, err = pcall(FS.delete, path)
    if ok then return true end
    return false, tostring(err)
end

function Window:GetConfigs()
    local out = {}
    if hasFS and FS.list and FS.isfolder and FS.isfolder(self._folder) then
        local ok, files = pcall(FS.list, self._folder)
        if ok then
            for _, path in ipairs(files) do
                local n = tostring(path):match("([^/\\]+)%.json$")
                if n then table.insert(out, n) end
            end
        end
    end
    table.sort(out)
    return out
end

function Window:SetAutoSave(enabled, name)
    self._autoSave = enabled
    if name then self._autoSaveName = name end
end

function Window:_QueueAutoSave()
    if not self._autoSave or self._loading or not hasFS then return end
    self._saveToken = (self._saveToken or 0) + 1
    local token = self._saveToken
    task.delay(1, function()
        if token == self._saveToken and not self._destroyed then self:SaveConfig(self._autoSaveName) end
    end)
end

-- ==========================================
-- WINDOW CREATION
-- ==========================================
function Library:CreateWindow(config)
    config = config or {}
    local self = setmetatable({}, Window)
    self.Flags = {}
    self._flagSetters = {}
    self._connections = {}
    self._themeUpdaters = {}
    self._tabs = {}
    self._currentTab = nil
    self._minimized = false
    self._visible = true
    self._searchText = ""
    self._folder = config.Folder or "UltimateUI"
    self._autoSave = config.AutoSave == true
    self._autoSaveName = config.ConfigName or "default"
    self._toggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    self._onClose = config.OnClose

    self.ThemeName = Library.Themes[config.Theme or ""] and config.Theme or "Midnight"
    self.Theme = table.clone(Library.Themes[self.ThemeName])
    if config.Accent then self.Theme.Accent = config.Accent end

    local camera = workspace.CurrentCamera
    local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local minSize = Vector2.new(math.min(480, vp.X - 20), math.min(320, vp.Y - 20))
    local wanted = config.Size or Vector2.new(680, 470)
    self._minSize = minSize
    self._size = Vector2.new(
        math.clamp(wanted.X, minSize.X, math.max(minSize.X, vp.X - 20)),
        math.clamp(wanted.Y, minSize.Y, math.max(minSize.Y, vp.Y - 20))
    )
    local sbW = config.SidebarWidth or (self._size.X < 560 and 140 or 170)

    -- ScreenGui
    local parentGui = config.Parent or getSafeParent()
    local guiName = config.Name or "UltimateUI"
    local old = parentGui:FindFirstChild(guiName)
    if old then old:Destroy() end
    local screenGui = Create("ScreenGui", {
        Name = guiName, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, Parent = parentGui,
    })
    self.ScreenGui = screenGui

    -- Main frame
    local mainFrame = Frame({
        Name = "Main", Active = true, ClipsDescendants = true,
        Size = UDim2.fromOffset(self._size.X, 0),
        Position = UDim2.new(0.5, -self._size.X / 2, 0.5, -self._size.Y / 2),
        Parent = screenGui,
    }, { Corner(12) })
    self:_Bind(mainFrame, "BackgroundColor3", "Background")
    self:_Stroke(mainFrame, "Stroke", 1.5)
    self.MainFrame = mainFrame
    Tween(mainFrame, 0.4, { Size = UDim2.fromOffset(self._size.X, self._size.Y) })

    -- Top bar
    local topBar = Frame({ Name = "TopBar", Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Parent = mainFrame })
    local accentLine = Frame({ Size = UDim2.new(1, 0, 0, 2), Parent = topBar }, {
        Create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }),
    })
    self:_Bind(accentLine, "BackgroundColor3", "Accent")
    local topLine = Frame({ Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), Parent = topBar })
    self:_Bind(topLine, "BackgroundColor3", "Stroke")

    local titleLbl = Lbl({
        Text = (config.Icon or "⚡") .. "  " .. (config.Title or "Ultimate UI"), Font = Enum.Font.GothamBold, TextSize = 15,
        Size = UDim2.new(1, -290, 0, 20), Position = UDim2.fromOffset(16, config.SubTitle and 7 or 14),
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = topBar,
    })
    self:_Bind(titleLbl, "TextColor3", "Text")
    if config.SubTitle then
        local sub = Lbl({
            Text = config.SubTitle, TextSize = 11, Size = UDim2.new(1, -290, 0, 14), Position = UDim2.fromOffset(16, 27),
            TextTruncate = Enum.TextTruncate.AtEnd, Parent = topBar,
        })
        self:_Bind(sub, "TextColor3", "TextDim")
    end

    local function topButton(text, xOffset)
        local b = Btn({
            Text = text, Font = Enum.Font.GothamBold, TextSize = 13, Size = UDim2.fromOffset(30, 30),
            Position = UDim2.new(1, xOffset, 0.5, -15), BackgroundTransparency = 0, Parent = topBar,
        }, { Corner(8) })
        self:_Bind(b, "BackgroundColor3", "Surface")
        self:_Bind(b, "TextColor3", "Text")
        return b
    end
    local btnMin = topButton("—", -76)
    local btnClose = topButton("✕", -40)
    self:_Hover(btnMin)
    if UserInputService.MouseEnabled then
        btnClose.MouseEnter:Connect(function() Tween(btnClose, 0.15, { BackgroundColor3 = self.Theme.Error }) end)
        btnClose.MouseLeave:Connect(function() Tween(btnClose, 0.15, { BackgroundColor3 = self.Theme.Surface }) end)
    end

    -- Search
    local searchWrap = Frame({ Size = UDim2.fromOffset(150, 28), Position = UDim2.new(1, -246, 0.5, -14), Parent = topBar }, { Corner(8) })
    self:_Bind(searchWrap, "BackgroundColor3", "Surface")
    self:_Stroke(searchWrap)
    local searchIcon = Lbl({ Text = "🔍", TextSize = 11, Size = UDim2.fromOffset(22, 28), Position = UDim2.fromOffset(6, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = searchWrap })
    local searchBox = Box({
        Size = UDim2.new(1, -32, 1, 0), Position = UDim2.fromOffset(28, 0), BackgroundTransparency = 1,
        PlaceholderText = "Tìm kiếm...", TextXAlignment = Enum.TextXAlignment.Left, Parent = searchWrap,
    })
    self:_Bind(searchBox, "TextColor3", "Text")
    self:_Bind(searchBox, "PlaceholderColor3", "TextDim")
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        self._searchText = searchBox.Text
        self:_ApplySearch()
    end)

    self:_MakeDraggable(mainFrame, topBar)

    -- Body
    local body = Frame({ Name = "Body", Size = UDim2.new(1, 0, 1, -48), Position = UDim2.fromOffset(0, 48), BackgroundTransparency = 1, ClipsDescendants = true, Parent = mainFrame })
    self._body = body

    -- Sidebar
    local sidebar = Frame({ Name = "Sidebar", Size = UDim2.new(0, sbW, 1, -20), Position = UDim2.fromOffset(10, 10), Parent = body }, { Corner(10) })
    self:_Bind(sidebar, "BackgroundColor3", "Surface")
    self:_Stroke(sidebar)

    local showProfile = config.ShowProfile ~= false
    local tabList = Create("ScrollingFrame", {
        Name = "Tabs", Size = UDim2.new(1, 0, 1, showProfile and -52 or 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = sidebar,
    }, { List(4), Pad(8, 8, 8, 8) })
    self._tabList = tabList

    if showProfile then
        local footer = Frame({ Size = UDim2.new(1, 0, 0, 50), Position = UDim2.new(0, 0, 1, -50), BackgroundTransparency = 1, Parent = sidebar })
        local fl = Frame({ Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 0), Parent = footer })
        self:_Bind(fl, "BackgroundColor3", "Stroke")
        local lp = Players.LocalPlayer
        local avatar = Create("ImageLabel", {
            Size = UDim2.fromOffset(30, 30), Position = UDim2.new(0, 10, 0.5, -14), BackgroundTransparency = 0, BorderSizePixel = 0, Parent = footer,
        }, { Corner(15) })
        self:_Bind(avatar, "BackgroundColor3", "SurfaceActive")
        local nameLbl = Lbl({
            Text = lp and lp.DisplayName or "Player", Font = Enum.Font.GothamMedium, TextSize = 12,
            Size = UDim2.new(1, -52, 0, 16), Position = UDim2.new(0, 46, 0.5, -14), TextTruncate = Enum.TextTruncate.AtEnd, Parent = footer,
        })
        self:_Bind(nameLbl, "TextColor3", "Text")
        local subLbl = Lbl({
            Text = "@" .. (lp and lp.Name or "player"), TextSize = 10, Size = UDim2.new(1, -52, 0, 14), Position = UDim2.new(0, 46, 0.5, 2),
            TextTruncate = Enum.TextTruncate.AtEnd, Parent = footer,
        })
        self:_Bind(subLbl, "TextColor3", "TextDim")
        if lp then
            task.spawn(function()
                local ok, img = pcall(function()
                    return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                end)
                if ok and avatar.Parent then avatar.Image = img end
            end)
        end
    end

    -- Content
    self._content = Frame({
        Name = "Content", Size = UDim2.new(1, -(sbW + 30), 1, -20), Position = UDim2.fromOffset(sbW + 20, 10),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = body,
    })

    -- Resize handle
    local resizeHandle = Btn({
        Text = "◢", TextSize = 12, Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -20, 1, -20), ZIndex = 5, Parent = mainFrame,
    })
    self:_Bind(resizeHandle, "TextColor3", "TextDim")
    self._resizeHandle = resizeHandle
    do
        local resizing, rInput, rStart, startSize = false, nil, nil, nil
        resizeHandle.InputBegan:Connect(function(input)
            if isPointer(input) and not self._minimized then
                resizing, rInput, rStart, startSize = true, input, input.Position, self._size
            end
        end)
        self:_Connect(UserInputService.InputChanged, function(input)
            if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input == rInput) then
                local d = input.Position - rStart
                local v = camera and camera.ViewportSize or vp
                local w = math.clamp(startSize.X + d.X, self._minSize.X, math.max(self._minSize.X, v.X - 20))
                local h = math.clamp(startSize.Y + d.Y, self._minSize.Y, math.max(self._minSize.Y, v.Y - 20))
                self._size = Vector2.new(w, h)
                mainFrame.Size = UDim2.fromOffset(w, h)
            end
        end)
        self:_Connect(UserInputService.InputEnded, function(input)
            if resizing and (input == rInput or input.UserInputType == Enum.UserInputType.MouseButton1) then resizing = false end
        end)
    end

    btnMin.MouseButton1Click:Connect(function() self:Minimize(not self._minimized) end)
    btnClose.MouseButton1Click:Connect(function()
        if config.ConfirmClose then
            self:Dialog({ Title = "Đóng giao diện?", Content = "Bạn có chắc muốn đóng UI không?", Buttons = {
                { Text = "Hủy" }, { Text = "Đóng", Primary = true, Callback = function() self:Destroy() end },
            } })
        else
            self:Destroy()
        end
    end)

    -- Toggle key
    self:_Connect(UserInputService.InputBegan, function(input, gp)
        if gp or self._listeningKey then return end
        if input.KeyCode == self._toggleKey and self._toggleKey ~= Enum.KeyCode.Unknown then self:Toggle() end
    end)

    -- Nút nổi cho mobile
    if config.MobileButton ~= false and UserInputService.TouchEnabled then
        local fab = Btn({
            Text = "⚡", TextSize = 20, BackgroundTransparency = 0, Size = UDim2.fromOffset(46, 46),
            Position = UDim2.new(0, 16, 0.5, -23), Parent = screenGui,
        }, { Corner(23) })
        self:_Bind(fab, "BackgroundColor3", "Accent")
        self:_Bind(fab, "TextColor3", "Text")
        local st = self:_MakeDraggable(fab, fab)
        fab.MouseButton1Click:Connect(function() if st.Moved < 6 then self:Toggle() end end)
    end

    -- Notification holder
    self._notifHolder = Frame({
        Name = "Notifications", Size = UDim2.new(0, 300, 1, -20), Position = UDim2.new(1, -310, 0, 10), BackgroundTransparency = 1, Parent = screenGui,
    }, { List(8, { VerticalAlignment = Enum.VerticalAlignment.Bottom }) })

    return self
end

function Window:Toggle(v)
    if v == nil then v = not self._visible end
    self._visible = v
    self.MainFrame.Visible = v
end

function Window:SetToggleKey(key)
    self._toggleKey = key or Enum.KeyCode.Unknown
end

function Window:Minimize(v)
    self._minimized = v
    if v then
        self._resizeHandle.Visible = false
        Tween(self.MainFrame, 0.3, { Size = UDim2.fromOffset(self._size.X, 48) })
        task.delay(0.25, function() if self._minimized then self._body.Visible = false end end)
    else
        self._body.Visible = true
        self._resizeHandle.Visible = true
        Tween(self.MainFrame, 0.3, { Size = UDim2.fromOffset(self._size.X, self._size.Y) })
    end
end

function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    for _, c in ipairs(self._connections) do c:Disconnect() end
    Tween(self.MainFrame, 0.25, { Size = UDim2.fromOffset(self._size.X, 0) })
    task.delay(0.3, function() self.ScreenGui:Destroy() end)
    if self._onClose then task.spawn(self._onClose) end
end

-- ==========================================
-- TABS
-- ==========================================
function Window:AddTab(name, icon)
    local tab = setmetatable({ Window = self, Name = name, _items = {}, _order = 0, _active = false }, Tab)

    local btn = Btn({ Name = name, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = #self._tabs + 1, Parent = self._tabList }, { Corner(8) })
    local indicator = Frame({ Size = UDim2.fromOffset(3, 16), Position = UDim2.new(0, 0, 0.5, -8), BackgroundTransparency = 1, Parent = btn }, { Corner(2) })
    self:_Bind(indicator, "BackgroundColor3", "Accent")
    local iconLbl = Lbl({ Text = icon or "•", TextSize = 14, Size = UDim2.fromOffset(22, 34), Position = UDim2.fromOffset(10, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = btn })
    local nameLbl = Lbl({
        Text = name, Font = Enum.Font.GothamMedium, Size = UDim2.new(1, -44, 1, 0), Position = UDim2.fromOffset(38, 0),
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
    })

    local function paint(instant)
        local t = self.Theme
        local a = tab._active
        local g1 = { BackgroundTransparency = a and 0 or 1, BackgroundColor3 = t.SurfaceActive }
        local g2 = { TextColor3 = a and t.Accent or t.TextDim }
        local g3 = { TextColor3 = a and t.Text or t.TextDim }
        local g4 = { BackgroundTransparency = a and 0 or 1 }
        if instant then
            for k, v in pairs(g1) do btn[k] = v end
            for k, v in pairs(g2) do iconLbl[k] = v end
            for k, v in pairs(g3) do nameLbl[k] = v end
            for k, v in pairs(g4) do indicator[k] = v end
        else
            Tween(btn, 0.15, g1); Tween(iconLbl, 0.15, g2); Tween(nameLbl, 0.15, g3); Tween(indicator, 0.15, g4)
        end
    end
    tab._paint = paint
    self:_OnTheme(function() paint(true) end)

    if UserInputService.MouseEnabled then
        btn.MouseEnter:Connect(function()
            if not tab._active then Tween(btn, 0.15, { BackgroundTransparency = 0.5, BackgroundColor3 = self.Theme.SurfaceHover }) end
        end)
        btn.MouseLeave:Connect(function()
            if not tab._active then Tween(btn, 0.15, { BackgroundTransparency = 1 }) end
        end)
    end

    local page = Create("ScrollingFrame", {
        Name = name, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false, Parent = self._content,
    }, { List(8), Pad(2, 2, 8, 10) })
    self:_Bind(page, "ScrollBarImageColor3", "Accent")
    tab.Page = page
    tab.Button = btn

    btn.MouseButton1Click:Connect(function() self:SelectTab(tab) end)

    table.insert(self._tabs, tab)
    if not self._currentTab then self:SelectTab(tab, true) end
    return tab
end

function Window:SelectTab(tab, instant)
    if self._currentTab == tab then return end
    local old = self._currentTab
    if old then
        old._active = false
        old.Page.Visible = false
        old._paint(false)
    end
    self._currentTab = tab
    tab._active = true
    tab._paint(instant)
    tab.Page.Visible = true
    if not instant then
        tab.Page.Position = UDim2.fromOffset(0, 16)
        Tween(tab.Page, 0.3, { Position = UDim2.fromOffset(0, 0) })
    end
    self:_ApplySearch()
end

function Window:_ApplySearch()
    local tab = self._currentTab
    if not tab then return end
    local q = self._searchText:lower()
    for _, item in ipairs(tab._items) do
        local show = true
        if q ~= "" then
            show = item.Name ~= nil and item.Name:lower():find(q, 1, true) ~= nil
        end
        item.Frame.Visible = show and not item.Hidden
    end
end

-- ==========================================
-- TAB: HELPERS
-- ==========================================
function Tab:_NextOrder()
    self._order += 1
    return self._order
end

function Tab:_Register(frame, name, element)
    local item = { Frame = frame, Name = name, Hidden = false }
    table.insert(self._items, item)
    local win = self.Window
    element.Instance = frame
    element.SetVisible = function(_, v)
        item.Hidden = not v
        win:_ApplySearch()
        if win._currentTab ~= self then frame.Visible = v end
    end
    element.Destroy = function()
        local i = table.find(self._items, item)
        if i then table.remove(self._items, i) end
        frame:Destroy()
    end
    return element
end

-- Card cơ bản: trả về card, header, title
function Tab:_Card(opts, height, reserve, titleHeight)
    local win = self.Window
    local card = Frame({
        Name = tostring(opts.Title or "Element"), Size = UDim2.new(1, 0, 0, height), AutomaticSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true, LayoutOrder = self:_NextOrder(), Parent = self.Page,
    }, { Corner(8), List(0) })
    win:_Bind(card, "BackgroundColor3", "Surface")
    win:_Stroke(card)

    local header = Frame({ Name = "Header", Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = 1, Parent = card })
    local title = Lbl({
        Name = "Title", Text = tostring(opts.Title or ""), Font = Enum.Font.GothamMedium,
        Size = UDim2.new(1, -(12 + (reserve or 0)), 0, titleHeight or height), Position = UDim2.fromOffset(12, 0),
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
    })
    win:_Bind(title, "TextColor3", "Text")

    if opts.Description and opts.Description ~= "" then
        local desc = Lbl({
            Name = "Description", Text = opts.Description, TextSize = 11, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Parent = card,
        }, { Pad(12, 0, 12, 10) })
        win:_Bind(desc, "TextColor3", "TextDim")
    end

    win:_Hover(card)
    return card, header, title
end

-- ==========================================
-- ELEMENTS
-- ==========================================

-- Section
function Tab:AddSection(text)
    local win = self.Window
    local upper = string.upper(tostring(text))
    local frame = Frame({ Name = "Section", Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = self:_NextOrder(), Parent = self.Page })
    local w = TextService:GetTextSize(upper, 11, Enum.Font.GothamBold, Vector2.new(1000, 26)).X
    local lbl = Lbl({ Text = upper, Font = Enum.Font.GothamBold, TextSize = 11, Size = UDim2.new(0, w + 4, 1, 0), Position = UDim2.fromOffset(2, 2), Parent = frame })
    win:_Bind(lbl, "TextColor3", "Accent")
    local line = Frame({ Size = UDim2.new(1, -(w + 16), 0, 1), Position = UDim2.new(0, w + 12, 0.5, 2), Parent = frame })
    win:_Bind(line, "BackgroundColor3", "Stroke")
    return self:_Register(frame, nil, {})
end

-- Divider
function Tab:AddDivider()
    local win = self.Window
    local frame = Frame({ Name = "Divider", Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1, LayoutOrder = self:_NextOrder(), Parent = self.Page })
    local line = Frame({ Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), Parent = frame })
    win:_Bind(line, "BackgroundColor3", "Stroke")
    return self:_Register(frame, nil, {})
end

-- Label
function Tab:AddLabel(text, wrap)
    local win = self.Window
    local lbl = Lbl({
        Name = "Label", Text = tostring(text), TextSize = 12, Size = UDim2.new(1, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.Y,
        TextWrapped = wrap ~= false, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = self:_NextOrder(), Parent = self.Page,
    }, { Pad(4, 2, 4, 2) })
    win:_Bind(lbl, "TextColor3", "TextDim")
    local el = {}
    el.Set = function(_, t) lbl.Text = tostring(t) end
    return self:_Register(lbl, tostring(text), el)
end

-- Paragraph
function Tab:AddParagraph(opts)
    local win = self.Window
    local card = Frame({
        Name = "Paragraph", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_NextOrder(), Parent = self.Page,
    }, { Corner(8), List(4), Pad(12, 10, 12, 10) })
    win:_Bind(card, "BackgroundColor3", "Surface")
    win:_Stroke(card)
    local title = Lbl({ Text = tostring(opts.Title or ""), Font = Enum.Font.GothamBold, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 1, Parent = card })
    win:_Bind(title, "TextColor3", "Text")
    local content = Lbl({ Text = tostring(opts.Content or ""), TextSize = 12, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Parent = card })
    win:_Bind(content, "TextColor3", "TextDim")
    local el = {}
    el.SetTitle = function(_, t) title.Text = tostring(t) end
    el.SetContent = function(_, t) content.Text = tostring(t) end
    return self:_Register(card, tostring(opts.Title or ""), el)
end

-- Button
function Tab:AddButton(opts, callback)
    if type(opts) == "string" then opts = { Title = opts, Callback = callback } end
    local win = self.Window
    local card, header, title = self:_Card(opts, 40, 30)
    local arrow = Lbl({ Text = "›", Font = Enum.Font.GothamBold, TextSize = 18, Size = UDim2.fromOffset(20, 40), Position = UDim2.new(1, -28, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = header })
    win:_Bind(arrow, "TextColor3", "Accent")
    local hit = Btn({ Size = UDim2.new(1, 0, 1, 0), Parent = header })

    local function click()
        if opts.Callback then task.spawn(opts.Callback) end
    end
    hit.InputBegan:Connect(function(input) if isPointer(input) then win:_Ripple(header, input) end end)
    hit.MouseButton1Click:Connect(click)

    local el = {}
    el.SetTitle = function(_, t) title.Text = tostring(t) end
    el.Fire = click
    return self:_Register(card, tostring(opts.Title or ""), el)
end

-- Toggle
function Tab:AddToggle(opts)
    local win = self.Window
    local state = opts.Default == true
    local card, header = self:_Card(opts, 40, 60)

    local track = Frame({ Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -50, 0.5, -10), Parent = header }, { Corner(10) })
    win:_Stroke(track)
    local knob = Frame({ Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 3, 0.5, -7), Parent = track }, { Corner(7) })
    local hit = Btn({ Size = UDim2.new(1, 0, 1, 0), Parent = header })

    local function render(instant)
        local g1 = { BackgroundColor3 = state and win.Theme.Accent or win.Theme.Background }
        local g2 = { Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = state and Color3.new(1, 1, 1) or win.Theme.TextDim }
        if instant then
            for k, v in pairs(g1) do track[k] = v end
            for k, v in pairs(g2) do knob[k] = v end
        else
            Tween(track, 0.2, g1); Tween(knob, 0.2, g2)
        end
    end
    win:_OnTheme(function() render(true) end)

    local fire, listeners
    local function set(v, silent)
        v = v == true
        if v == state then return end
        state = v
        render(false)
        if not silent then fire(state) end
    end
    fire, listeners = win:_Element(opts, function() return state end, function(v) set(v) end)

    hit.MouseButton1Click:Connect(function() set(not state) end)

    local el = {}
    el.Set = function(_, v, silent) set(v, silent) end
    el.Get = function() return state end
    el.OnChanged = function(_, fn) table.insert(listeners, fn) end
    return self:_Register(card, tostring(opts.Title or ""), el)
end

-- Slider
function Tab:AddSlider(opts)
    local win = self.Window
    local min, max = opts.Min or 0, opts.Max or 100
    local inc = opts.Increment or 1
    local suffix = opts.Suffix or ""
    local decimals = 0
    local frac = string.format("%.10g", inc):match("%.(%d+)")
    if frac then decimals = #frac end

    local function snap(v)
        v = math.clamp(v, min, max)
        v = min + math.floor((v - min) / inc + 0.5) * inc
        v = math.clamp(v, min, max)
        return tonumber(string.format("%." .. decimals .. "f", v))
    end
    local value = snap(opts.Default or min)

    local card, header = self:_Card(opts, 56, 92, 32)
    local valueBox = Box({
        Size = UDim2.fromOffset(80, 20), Position = UDim2.new(1, -92, 0, 6), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Parent = header,
    })
    win:_Bind(valueBox, "TextColor3", "Accent")

    local hit = Frame({ Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(12, 32), BackgroundTransparency = 1, Parent = header })
    local bar = Frame({ Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3), Parent = hit }, { Corner(3) })
    win:_Bind(bar, "BackgroundColor3", "Background")
    local fill = Frame({ Size = UDim2.new(0, 0, 1, 0), Parent = bar }, { Corner(3) })
    win:_Bind(fill, "BackgroundColor3", "Accent")
    local knob = Frame({ Size = UDim2.fromOffset(12, 12), Parent = hit }, { Corner(6) })
    win:_Bind(knob, "BackgroundColor3", "Text")

    local function render()
        local f = (max == min) and 0 or (value - min) / (max - min)
        fill.Size = UDim2.new(f, 0, 1, 0)
        knob.Position = UDim2.new(f, -6, 0.5, -6)
        valueBox.Text = tostring(value) .. suffix
    end
    render()

    local fire, listeners
    local function set(v, silent)
        v = snap(v)
        if v == value then return end
        value = v
        render()
        if not silent then fire(value) end
    end
    fire, listeners = win:_Element(opts, function() return value end, function(v) if type(v) == "number" then set(v) end end)

    win:_Drag(hit, function(pos)
        local f = math.clamp((pos.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        set(min + (max - min) * f)
    end)

    valueBox.Focused:Connect(function() valueBox.Text = tostring(value) end)
    valueBox.FocusLost:Connect(function()
        local n = tonumber(valueBox.Text)
        if n then set(n) end
        render()
    end)

    local el = {}
    el.Set = function(_, v, silent) set(v, silent) end
    el.Get = function() return value end
    el.OnChanged = function(_, fn) table.insert(listeners, fn) end
    return self:_Register(card, tostring(opts.Title or ""), el)
end

-- Dropdown (Single / Multi)
function Tab:AddDropdown(opts)
    local win = self.Window
    local multi = opts.Multi == true
    local options = {}
    for _, o in ipairs(opts.Options or {}) do table.insert(options, tostring(o)) end
    local maxVisible = opts.MaxVisible or 5
    local open = false
    local single = nil
    local multiSet = {}
    local buttons = {}

    local function inOptions(o) return table.find(options, o) ~= nil end

    if multi then
        for _, o in ipairs(opts.Default or {}) do if inOptions(o) then multiSet[o] = true end end
    else
        if opts.Default ~= nil and inOptions(opts.Default) then single = opts.Default
        elseif opts.AllowNone ~= true then single = options[1] end
    end

    local card, header, title = self:_Card(opts, 40, 0)
    title.Size = UDim2.new(0.45, -12, 1, 0)
    local valueLbl = Lbl({
        Size = UDim2.new(0.55, -36, 1, 0), Position = UDim2.new(0.45, 0, 0, 0), TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
    })
    win:_Bind(valueLbl, "TextColor3", "Accent")
    local chev = Lbl({ Text = "▾", TextSize = 14, Size = UDim2.fromOffset(20, 40), Position = UDim2.new(1, -28, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = header })
    win:_Bind(chev, "TextColor3", "TextDim")
    local hit = Btn({ Size = UDim2.new(1, 0, 1, 0), Parent = header })

    local wrap = Frame({ Name = "Body", Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = 5, Parent = card }, { List(6), Pad(8, 2, 8, 8) })
    local searchBox = Box({
        Size = UDim2.new(1, 0, 0, 28), PlaceholderText = "Tìm...", LayoutOrder = 1, Parent = wrap,
    }, { Corner(6), Pad(8, 0, 8, 0) })
    win:_Bind(searchBox, "BackgroundColor3", "Background")
    win:_Bind(searchBox, "TextColor3", "Text")
    win:_Bind(searchBox, "PlaceholderColor3", "TextDim")
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    local list = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = wrap,
    }, { List(2) })
    win:_Bind(list, "ScrollBarImageColor3", "Accent")

    local function isSelected(o)
        if multi then return multiSet[o] == true end
        return single == o
    end

    local function getValue()
        if multi then
            local out = {}
            for _, o in ipairs(options) do if multiSet[o] then table.insert(out, o) end end
            return out
        end
        return single
    end

    local function updateValueLabel()
        if multi then
            local v = getValue()
            valueLbl.Text = #v == 0 and "Chưa chọn" or table.concat(v, ", ")
        else
            valueLbl.Text = single or "Chưa chọn"
        end
    end

    local function paintOne(o)
        local e = buttons[o]
        if not e then return end
        local sel = isSelected(o)
        e.Button.BackgroundTransparency = sel and 0 or 1
        e.Button.BackgroundColor3 = win.Theme.SurfaceActive
        e.Label.TextColor3 = sel and win.Theme.Accent or win.Theme.Text
        e.Check.Visible = sel
        e.Check.TextColor3 = win.Theme.Accent
    end
    local function paintAll() for o in pairs(buttons) do paintOne(o) end end
    win:_OnTheme(paintAll)

    local function resize()
        local h = 0
        if open then
            local count = 0
            for _, e in pairs(buttons) do if e.Button.Visible then count += 1 end end
            local listH = math.min(count, maxVisible) * 30
            list.Size = UDim2.new(1, 0, 0, listH)
            h = 10 + (searchBox.Visible and 34 or 0) + listH
        end
        Tween(wrap, 0.25, { Size = UDim2.new(1, 0, 0, h) })
    end

    local fire, listeners
    local function setOpen(v)
        open = v
        Tween(chev, 0.2, { Rotation = v and 180 or 0 })
        if v then searchBox.Text = "" end
        resize()
    end

    local function rebuild()
        for _, e in pairs(buttons) do e.Button:Destroy() end
        buttons = {}
        searchBox.Visible = opts.Search == true or (opts.Search ~= false and #options > 7)
        for i, o in ipairs(options) do
            local b = Btn({ Name = o, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = i, Parent = list }, { Corner(6) })
            local l = Lbl({ Text = o, Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(10, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
            local c = Lbl({ Text = "✓", Font = Enum.Font.GothamBold, Size = UDim2.fromOffset(20, 28), Position = UDim2.new(1, -24, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = b })
            buttons[o] = { Button = b, Label = l, Check = c }
            if UserInputService.MouseEnabled then
                b.MouseEnter:Connect(function()
                    if not isSelected(o) then b.BackgroundColor3 = win.Theme.SurfaceHover; b.BackgroundTransparency = 0.4 end
                end)
                b.MouseLeave:Connect(function() paintOne(o) end)
            end
            b.MouseButton1Click:Connect(function()
                if multi then
                    multiSet[o] = (not multiSet[o]) or nil
                else
                    single = o
                end
                paintAll()
                updateValueLabel()
                fire(getValue())
                if not multi then setOpen(false) end
            end)
        end
        paintAll()
        updateValueLabel()
    end

    fire, listeners = win:_Element(opts, getValue, function(v)
        if multi then
            if type(v) ~= "table" then return end
            multiSet = {}
            for _, o in ipairs(v) do if inOptions(o) then multiSet[o] = true end end
        else
            if v ~= nil and not inOptions(v) then return end
            single = v
        end
        paintAll(); updateValueLabel(); fire(getValue())
    end)

    rebuild()

    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = searchBox.Text:lower()
        for o, e in pairs(buttons) do e.Button.Visible = q == "" or o:lower():find(q, 1, true) ~= nil end
        resize()
    end)
    hit.MouseButton1Click:Connect(function() setOpen(not open) end)

    local el = {}
    el.Get = function() return getValue() end
    el.Set = function(_, v, silent)
        if multi then
            multiSet = {}
            for _, o in ipairs(type(v) == "table" and v or {}) do if inOptions(o) then multiSet[o] = true end end
        else
            if v ~= nil and not inOptions(v) then return end
            single = v
        end
        paintAll(); updateValueLabel()
        if not silent then fire(getValue()) end
    end
    el.SetOptions = function(_, newOptions)
        options = {}
        for _, o in ipairs(newOptions or {}) do table.insert(options, tostring(o)) end
        if multi then
            for o in pairs(multiSet) do if not inOptions(o) then multiSet[o] = nil end end
        elseif single and not inOptions(single) then
            single = (opts.AllowNone ~= true) and options[1] or nil
        end
        rebuild()
        if open then resize() end
    end
    el.OnChanged = function(_, fn) table.insert(listeners, fn) end
    return self:_Register(card, tostring(opts.Title or ""), el)
end

function Tab:AddMultiDropdown(opts)
    opts.Multi = true
    return self:AddDropdown(opts)
end

-- Textbox
function Tab:AddTextbox(opts)
    local win = self.Window
    local text = tostring(opts.Default or "")
    local card, header, title = self:_Card(opts, 40, 0)
    title.Size = UDim2.new(0.5, -12, 1, 0)

    local box = Box({
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0.45, 0, 0, 26),
        Text = text, PlaceholderText = opts.Placeholder or "...", Parent = header,
    }, { Corner(6), Pad(8, 0, 8, 0) })
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClipsDescendants = true
    win:_Bind(box, "BackgroundColor3", "Background")
    win:_Bind(box, "TextColor3", "Text")
    win:_Bind(box, "PlaceholderColor3", "TextDim")
    local st = win:_Stroke(box)
    box.Focused:Connect(function() Tween(st, 0.15, { Color = win.Theme.Accent }) end)
    box.FocusLost:Connect(function() Tween(st, 0.15, { Color = win.Theme.Stroke }) end)

    if opts.Numeric then
        box:GetPropertyChangedSignal("Text"):Connect(function()
            local cleaned = box.Text:gsub("[^%d%.%-]", "")
            if cleaned ~= box.Text then box.Text = cleaned end
        end)
    end

    local fire, listeners
    local function set(v, silent)
        text = tostring(v)
        box.Text = text
        if not silent then fire(text) end
    end
    fire, listeners = win:_Element(opts, function() return text end, function(v) set(v) end)

    box.FocusLost:Connect(function(enter)
        if opts.RequireEnter and not enter then box.Text = text return end
        if box.Text ~= text then
            text = box.Text
            fire(text)
        end
    end)

    local el = {}
    el.Set = function(_, v, silent) set(v, silent) end
    el.Get = function() return text end
    el.OnChanged = function(_, fn) table.insert(listeners, fn) end
    return self:_Register(card, tostring(opts.Title or ""), el)
end

-- Keybind (Callback = khi đổi phím, Pressed = khi nhấn phím)
function Tab:AddKeybind(opts)
    local win = self.Window
    local key = opts.Default or Enum.KeyCode.Unknown
    local listening = false
    local card, header = self:_Card(opts, 40, 100)

    local keyBtn = Btn({
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(84, 24),
        BackgroundTransparency = 0, Font = Enum.Font.GothamBold, TextSize = 11, Parent = header,
    }, { Corner(6) })
    win:_Bind(keyBtn, "BackgroundColor3", "Background")
    win:_Stroke(keyBtn)

    local function render()
        keyBtn.Text = listening and "..." or (key == Enum.KeyCode.Unknown and "None" or key.Name)
        keyBtn.TextColor3 = listening and win.Theme.Accent or win.Theme.Text
    end
    win:_OnTheme(render)

    local fire, listeners
    local function set(k, silent)
        key = k or Enum.KeyCode.Unknown
        render()
        if not silent then fire(key) end
    end
    fire, listeners = win:_Element(opts, function() return key end, function(v) if typeof(v) == "EnumItem" then set(v) end end)

    keyBtn.MouseButton1Click:Connect(function()
        listening = true
        win._listeningKey = true
        render()
    end)

    win:_Connect(UserInputService.InputBegan, function(input, gp)
        if listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                listening = false
                win._listeningKey = false
                if input.KeyCode == Enum.KeyCode.Escape then render()
                elseif input.KeyCode == Enum.KeyCode.Backspace then set(Enum.KeyCode.Unknown)
                else set(input.KeyCode) end
            end
            return
        end
        if gp or win._listeningKey then return end
        if key ~= Enum.KeyCode.Unknown and input.KeyCode == key and opts.Pressed then
            task.spawn(opts.Pressed, key)
        end
    end)

    local el = {}
    el.Set = function(_, k, silent) set(k, silent) end
    el.Get = function() return key end
    el.OnChanged = function(_, fn) table.insert(listeners, fn) end
    return self:_Register(card, tostring(opts.Title or ""), el)
end

-- ColorPicker (SV map + Hue + Hex)
function Tab:AddColorPicker(opts)
    local win = self.Window
    local color = opts.Default or Color3.fromRGB(255, 255, 255)
    local h, s, v = color:ToHSV()
    local open = false

    local card, header = self:_Card(opts, 40, 60)
    local swatch = Frame({ Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -56, 0.5, -11), Parent = header }, { Corner(6) })
    win:_Stroke(swatch)
    local hit = Btn({ Size = UDim2.new(1, 0, 1, 0), Parent = header })

    local wrap = Frame({ Name = "Body", Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = 5, Parent = card }, { List(8), Pad(10, 2, 10, 10) })

    local map = Frame({ Size = UDim2.new(1, 0, 0, 110), LayoutOrder = 1, Parent = wrap }, { Corner(6) })
    local white = Frame({ Size = UDim2.new(1, 0, 1, 0), Parent = map }, {
        Corner(6),
        Create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }),
    })
    local black = Frame({ Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), Parent = map }, {
        Corner(6),
        Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }),
    })
    local mapKnob = Frame({ Size = UDim2.fromOffset(12, 12), Parent = map }, {
        Corner(6), Create("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2 }),
    })

    local hueBar = Frame({ Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 2, Parent = wrap }, {
        Corner(7),
        Create("UIGradient", { Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)), ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
        }) }),
    })
    local hueKnob = Frame({ Size = UDim2.new(0, 6, 1, 6), Parent = hueBar }, {
        Corner(3), Create("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.5 }),
    })

    local hexBox = Box({ Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 3, Parent = wrap }, { Corner(6) })
    win:_Bind(hexBox, "BackgroundColor3", "Background")
    win:_Bind(hexBox, "TextColor3", "Text")
    win:_Stroke(hexBox)

    local function render()
        color = Color3.fromHSV(h, s, v)
        swatch.BackgroundColor3 = color
        map.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        mapKnob.Position = UDim2.new(s, -6, 1 - v, -6)
        hueKnob.Position = UDim2.new(h, -3, 0, -3)
        hexBox.Text = toHex(color)
    end
    render()

    local fire, listeners
    local function set(c, silent)
        h, s, v = c:ToHSV()
        render()
        if not silent then fire(color) end
    end
    fire, listeners = win:_Element(opts, function() return color end, function(c) if typeof(c) == "Color3" then set(c) end end)

    win:_Drag(map, function(pos)
        s = math.clamp((pos.X - map.AbsolutePosition.X) / math.max(map.AbsoluteSize.X, 1), 0, 1)
        v = 1 - math.clamp((pos.Y - map.AbsolutePosition.Y) / math.max(map.AbsoluteSize.Y, 1), 0, 1)
        render(); fire(color)
    end)
    win:_Drag(hueBar, function(pos)
        h = math.clamp((pos.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 0.999)
        render(); fire(color)
    end)
    hexBox.FocusLost:Connect(function()
        local c = fromHex(hexBox.Text)
        if c then set(c) else render() end
    end)

    hit.MouseButton1Click:Connect(function()
        open = not open
        Tween(wrap, 0.25, { Size = UDim2.new(1, 0, 0, open and 178 or 0) })
    end)

    local el = {}
    el.Set = function(_, c, silent) set(c, silent) end
    el.Get = function() return color end
    el.OnChanged = function(_, fn) table.insert(listeners, fn) end
    return self:_Register(card, tostring(opts.Title or ""), el)
end

-- Progress Bar
function Tab:AddProgressBar(opts)
    local win = self.Window
    local percent = math.clamp(opts.Default or 0, 0, 100)
    local card, header = self:_Card(opts, 48, 60, 30)
    local pct = Lbl({
        Text = math.floor(percent) .. "%", Font = Enum.Font.GothamBold, TextSize = 12, Size = UDim2.fromOffset(50, 30),
        Position = UDim2.new(1, -62, 0, 0), TextXAlignment = Enum.TextXAlignment.Right, Parent = header,
    })
    win:_Bind(pct, "TextColor3", "Accent")
    local bar = Frame({ Size = UDim2.new(1, -24, 0, 6), Position = UDim2.fromOffset(12, 33), Parent = header }, { Corner(3) })
    win:_Bind(bar, "BackgroundColor3", "Background")
    local fill = Frame({ Size = UDim2.new(percent / 100, 0, 1, 0), Parent = bar }, { Corner(3) })
    win:_Bind(fill, "BackgroundColor3", "Accent")

    local el = {}
    el.Set = function(_, p)
        percent = math.clamp(p, 0, 100)
        Tween(fill, 0.3, { Size = UDim2.new(percent / 100, 0, 1, 0) })
        pct.Text = math.floor(percent) .. "%"
    end
    el.Get = function() return percent end
    return self:_Register(card, tostring(opts.Title or ""), el)
end

-- ==========================================
-- NOTIFICATION & DIALOG
-- ==========================================
function Window:Notify(a, b, c)
    local opts = type(a) == "table" and a or { Title = a, Content = b, Duration = c }
    local t = self.Theme
    local colors = { Info = t.Accent, Success = t.Success, Warning = t.Warning, Error = t.Error }
    local color = colors[opts.Type or "Info"] or t.Accent
    local duration = opts.Duration or 4
    local content = tostring(opts.Content or "")
    local width = 300
    local textH = content ~= "" and TextService:GetTextSize(content, 12, Enum.Font.Gotham, Vector2.new(width - 30, 1000)).Y or 0
    local height = 36 + textH + (content ~= "" and 12 or 4)

    local holder = Frame({ Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, Parent = self._notifHolder })
    local card = Frame({
        Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(1.3, 0, 0, 0), BackgroundColor3 = t.Surface, ClipsDescendants = true, Parent = holder,
    }, { Corner(10), Create("UIStroke", { Color = t.Stroke, Thickness = 1 }) })
    Frame({ Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = color, Parent = card })
    Lbl({ Text = tostring(opts.Title or "Thông báo"), Font = Enum.Font.GothamBold, Size = UDim2.new(1, -28, 0, 18), Position = UDim2.fromOffset(14, 8), TextColor3 = t.Text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
    if content ~= "" then
        Lbl({ Text = content, TextSize = 12, Size = UDim2.new(1, -28, 0, textH), Position = UDim2.fromOffset(14, 28), TextColor3 = t.TextDim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = card })
    end
    local timer = Frame({ Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = color, Parent = card })
    local dismiss = Btn({ Size = UDim2.new(1, 0, 1, 0), Parent = card })

    Tween(card, 0.4, { Position = UDim2.new(0, 0, 0, 0) })
    Tween(timer, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

    local closed = false
    local function close()
        if closed then return end
        closed = true
        Tween(card, 0.3, { Position = UDim2.new(1.3, 0, 0, 0) })
        task.wait(0.3)
        Tween(holder, 0.2, { Size = UDim2.new(1, 0, 0, 0) })
        task.wait(0.2)
        holder:Destroy()
    end
    dismiss.MouseButton1Click:Connect(function() task.spawn(close) end)
    task.delay(duration, function() task.spawn(close) end)
end

function Window:Dialog(opts)
    local t = self.Theme
    local content = tostring(opts.Content or "")
    local width = 320
    local textH = content ~= "" and TextService:GetTextSize(content, 12, Enum.Font.Gotham, Vector2.new(width - 32, 1000)).Y or 0
    local height = 16 + 22 + 8 + textH + 20 + 32 + 16

    local overlay = Btn({ Name = "DialogOverlay", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 50, Parent = self.ScreenGui })
    Tween(overlay, 0.2, { BackgroundTransparency = 0.5 })
    local scale = Create("UIScale", { Scale = 0.9 })
    local dialog = Frame({
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = t.Surface, Active = true, Parent = overlay,
    }, { Corner(12), Create("UIStroke", { Color = t.Stroke, Thickness = 1 }), scale })
    Tween(scale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)

    Lbl({ Text = tostring(opts.Title or "Xác nhận"), Font = Enum.Font.GothamBold, TextSize = 15, Size = UDim2.new(1, -32, 0, 22), Position = UDim2.fromOffset(16, 16), TextColor3 = t.Text, Parent = dialog })
    if content ~= "" then
        Lbl({ Text = content, TextSize = 12, Size = UDim2.new(1, -32, 0, textH), Position = UDim2.fromOffset(16, 46), TextColor3 = t.TextDim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = dialog })
    end

    local row = Frame({ Size = UDim2.new(1, -32, 0, 32), Position = UDim2.new(0, 16, 1, -48), BackgroundTransparency = 1, Parent = dialog }, {
        List(8, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right }),
    })

    local function close()
        Tween(overlay, 0.15, { BackgroundTransparency = 1 })
        Tween(scale, 0.15, { Scale = 0.9 })
        task.delay(0.16, function() overlay:Destroy() end)
    end

    local buttons = opts.Buttons or { { Text = "Hủy" }, { Text = "Xác nhận", Primary = true } }
    for i, def in ipairs(buttons) do
        local b = Btn({
            Text = def.Text or "OK", Font = Enum.Font.GothamBold, TextSize = 12, Size = UDim2.fromOffset(def.Width or 96, 32),
            BackgroundTransparency = 0, BackgroundColor3 = def.Primary and t.Accent or t.Background, TextColor3 = t.Text, LayoutOrder = i, Parent = row,
        }, { Corner(8) })
        if not def.Primary then Create("UIStroke", { Color = t.Stroke, Thickness = 1, Parent = b }) end
        b.MouseButton1Click:Connect(function()
            close()
            if def.Callback then task.spawn(def.Callback) end
        end)
    end
    return close
end

-- ==========================================
-- SETTINGS TAB (dựng sẵn)
-- ==========================================
function Window:BuildSettingsTab(name, icon)
    local tab = self:AddTab(name or "Cài đặt", icon or "⚙")

    tab:AddSection("Giao diện")
    local themeNames = {}
    for n in pairs(Library.Themes) do table.insert(themeNames, n) end
    table.sort(themeNames)

    local accentPicker
    tab:AddDropdown({
        Title = "Chủ đề", Options = themeNames, Default = self.ThemeName, Flag = "_ui_theme",
        Callback = function(n)
            self:SetTheme(n)
            if accentPicker then
                accentPicker:Set(self.Theme.Accent, true)
                self.Flags._ui_accent = self.Theme.Accent
            end
        end,
    })
    accentPicker = tab:AddColorPicker({
        Title = "Màu nhấn (Accent)", Default = self.Theme.Accent, Flag = "_ui_accent",
        Callback = function(c) self:SetAccent(c) end,
    })
    tab:AddKeybind({
        Title = "Phím ẩn/hiện UI", Default = self._toggleKey, Flag = "_ui_togglekey",
        Description = "Esc: huỷ  •  Backspace: bỏ phím",
        Callback = function(k) self:SetToggleKey(k) end,
    })

    tab:AddSection("Cấu hình")
    local nameBox = tab:AddTextbox({ Title = "Tên cấu hình", Placeholder = "default", Default = self._autoSaveName })
    local configList = tab:AddDropdown({ Title = "Cấu hình đã lưu", Options = self:GetConfigs(), AllowNone = true, Search = true })

    local function currentName()
        local n = configList:Get()
        if n and n ~= "" then return n end
        local typed = nameBox:Get()
        return (typed ~= "" and typed) or self._autoSaveName
    end

    tab:AddButton({ Title = "💾  Lưu cấu hình", Callback = function()
        local n = nameBox:Get() ~= "" and nameBox:Get() or self._autoSaveName
        local ok, err = self:SaveConfig(n)
        self:Notify({ Title = ok and "Đã lưu" or "Lỗi", Content = ok and ("Cấu hình: " .. n) or tostring(err), Type = ok and "Success" or "Error" })
        configList:SetOptions(self:GetConfigs())
    end })
    tab:AddButton({ Title = "📂  Tải cấu hình", Callback = function()
        local n = currentName()
        local ok, err = self:LoadConfig(n)
        self:Notify({ Title = ok and "Đã tải" or "Lỗi", Content = ok and ("Cấu hình: " .. n) or tostring(err), Type = ok and "Success" or "Error" })
    end })
    tab:AddButton({ Title = "🗑  Xoá cấu hình", Callback = function()
        local n = currentName()
        self:Dialog({ Title = "Xoá cấu hình?", Content = "Cấu hình \"" .. n .. "\" sẽ bị xoá vĩnh viễn.", Buttons = {
            { Text = "Hủy" },
            { Text = "Xoá", Primary = true, Callback = function()
                local ok, err = self:DeleteConfig(n)
                self:Notify({ Title = ok and "Đã xoá" or "Lỗi", Content = ok and n or tostring(err), Type = ok and "Success" or "Error" })
                configList:SetOptions(self:GetConfigs())
            end },
        } })
    end })
    tab:AddToggle({ Title = "Tự động lưu", Default = self._autoSave, Description = "Lưu vào cấu hình khi có thay đổi",
        Callback = function(v) self:SetAutoSave(v, nameBox:Get() ~= "" and nameBox:Get() or nil) end })

    if not hasFS then
        tab:AddLabel("⚠ Executor hiện tại không hỗ trợ ghi/đọc file — Config sẽ không hoạt động.")
    end

    tab:AddSection("Khác")
    tab:AddButton({ Title = "⏻  Đóng giao diện (Unload)", Callback = function()
        self:Dialog({ Title = "Đóng UI?", Content = "Giao diện sẽ bị huỷ hoàn toàn.", Buttons = {
            { Text = "Hủy" }, { Text = "Đóng", Primary = true, Callback = function() self:Destroy() end },
        } })
    end })

    return tab
end

return Library

--[[ ===================== VÍ DỤ SỬ DỤNG =====================

local Library = loadstring(readfile("UltimateUI_V6.lua"))()

local Win = Library:CreateWindow({
    Title = "Ultimate UI", SubTitle = "v6.0", Icon = "⚡",
    Theme = "Midnight",            -- Midnight / Ocean / Rose / Emerald / Light
    ToggleKey = Enum.KeyCode.RightShift,
    Folder = "UltimateUI", ConfigName = "default", AutoSave = false,
    Size = Vector2.new(680, 470),
})

local Main = Win:AddTab("Chính", "🏠")
Main:AddSection("Cơ bản")
Main:AddButton({ Title = "Nhấn thử", Description = "Hiện thông báo", Callback = function()
    Win:Notify({ Title = "Xin chào", Content = "Đây là thông báo Success", Type = "Success", Duration = 4 })
end })
local tg = Main:AddToggle({ Title = "Bật tính năng", Default = false, Flag = "feature", Callback = function(v) print("Toggle", v) end })
Main:AddSlider({ Title = "Tốc độ", Min = 0, Max = 100, Default = 16, Increment = 1, Suffix = " st/s", Flag = "speed", Callback = print })
Main:AddSlider({ Title = "Độ trong", Min = 0, Max = 1, Default = 0.5, Increment = 0.05, Flag = "alpha" })
Main:AddDropdown({ Title = "Chế độ", Options = { "Dễ", "Vừa", "Khó" }, Default = "Vừa", Flag = "mode", Callback = print })
Main:AddDropdown({ Title = "Nhiều lựa chọn", Multi = true, Options = { "A", "B", "C", "D" }, Default = { "A" }, Flag = "multi" })
Main:AddTextbox({ Title = "Tên", Placeholder = "Nhập...", Flag = "name", Callback = print })
Main:AddKeybind({ Title = "Phím tắt", Default = Enum.KeyCode.F, Flag = "key", Pressed = function() print("Đã nhấn!") end })
Main:AddColorPicker({ Title = "Màu ESP", Default = Color3.fromRGB(255, 80, 80), Flag = "esp", Callback = print })
local pb = Main:AddProgressBar({ Title = "Tiến độ", Default = 30 })
pb:Set(75)

Win:BuildSettingsTab()   -- tab cài đặt: theme, accent, phím ẩn/hiện, config
Win:LoadConfig()         -- (tuỳ chọn) nạp cấu hình "default" nếu có

======================================================== ]]
