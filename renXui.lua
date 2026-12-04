--[[
    MIDNIGHT GLASS UI (V4 - FULL FEATURES)
    Sử dụng: local Library = loadstring(game:HttpGet("LINK_RAW_CUA_BAN"))()
--]]

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Library = {}
Library.__index = Library

-- Bảng màu Theme
local Theme = {
    Background = Color3.fromRGB(18, 18, 22),
    Surface = Color3.fromRGB(26, 26, 32),
    SurfaceHover = Color3.fromRGB(36, 36, 44),
    SurfaceActive = Color3.fromRGB(45, 45, 55),
    Accent = Color3.fromRGB(138, 43, 226), -- Violet
    Text = Color3.fromRGB(240, 240, 245),
    TextDim = Color3.fromRGB(120, 120, 135),
    Stroke = Color3.fromRGB(48, 48, 58)
}

local function Create(className, props, children)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do inst[k] = v end
    for _, child in pairs(children or {}) do child.Parent = inst end
    return inst
end

local function Tween(inst, time, props)
    local tween = TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end

-- ==========================================
-- KHỞI TẠO CỬA SỔ CHÍNH
-- ==========================================
function Library:CreateWindow(config)
    local self = setmetatable({}, Library)
    self._minimized = false
    self._currentTab = nil

    local screenGui = Create("ScreenGui", {
        Name = "MidnightGlassUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    })
    self.ScreenGui = screenGui

    -- Khung chính
    local mainFrame = Create("Frame", {
        Size = UDim2.new(0, 620, 0, 450),
        Position = UDim2.new(0.5, -310, 0.5, -225),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Active = true,
        ClipsDescendants = true,
        Parent = screenGui
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 12) }),
        Create("UIStroke", { Color = Theme.Stroke, Thickness = 1.5 })
    })
    self.MainFrame = mainFrame

    -- Thanh tiêu đề
    local topBar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundTransparency = 1,
        Parent = mainFrame
    })
    Create("TextLabel", {
        Text = config.Title or "Midnight UI",
        Size = UDim2.new(0, 300, 1, 0),
        Position = UDim2.new(0, 20, 0, 0),
        BackgroundTransparency = 1,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = topBar
    })

    -- Nút Minimize & Close
    local btnMin = Create("TextButton", { Text = "—", Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -75, 0.5, -15), BackgroundColor3 = Theme.Surface, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, AutoButtonColor = false, Parent = topBar }, {Create("UICorner", {CornerRadius = UDim.new(0, 6)})})
    local btnClose = Create("TextButton", { Text = "✕", Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -40, 0.5, -15), BackgroundColor3 = Theme.Surface, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, AutoButtonColor = false, Parent = topBar }, {Create("UICorner", {CornerRadius = UDim.new(0, 6)})})

    btnMin.MouseEnter:Connect(function() Tween(btnMin, 0.15, {BackgroundColor3 = Theme.SurfaceHover}) end)
    btnMin.MouseLeave:Connect(function() Tween(btnMin, 0.15, {BackgroundColor3 = Theme.Surface}) end)
    btnClose.MouseEnter:Connect(function() Tween(btnClose, 0.15, {BackgroundColor3 = Color3.fromRGB(255, 75, 75)}) end)
    btnClose.MouseLeave:Connect(function() Tween(btnClose, 0.15, {BackgroundColor3 = Theme.Surface}) end)

    self:_MakeDraggable(mainFrame, topBar)

    -- Khung Body (Chứa Sidebar và Content)
    local bodyFrame = Create("Frame", {
        Size = UDim2.new(1, 0, 1, -50),
        Position = UDim2.new(0, 0, 0, 50),
        BackgroundTransparency = 1,
        Parent = mainFrame
    })

    -- Fix Minimize
    btnMin.MouseButton1Click:Connect(function()
        self._minimized = not self._minimized
        if self._minimized then
            -- Thu nhỏ
            Tween(mainFrame, 0.3, {Size = UDim2.new(0, 620, 0, 50)})
            bodyFrame.Visible = false
        else
            -- Mở rộng
            bodyFrame.Visible = true
            Tween(mainFrame, 0.3, {Size = UDim2.new(0, 620, 0, 450)})
        end
    end)

    btnClose.MouseButton1Click:Connect(function()
        Tween(mainFrame, 0.2, {Size = UDim2.new(0, 0, 0, 0)})
        task.wait(0.2)
        screenGui:Destroy()
    end)

    -- Sidebar
    local sidebar = Create("Frame", {
        Size = UDim2.new(0, 170, 1, -20),
        Position = UDim2.new(0, 10, 0, 10),
        BackgroundColor3 = Theme.Surface,
        Parent = bodyFrame
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
        Create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
    })
    self.Sidebar = sidebar

    -- Content Wrapper
    local contentWrapper = Create("ScrollingFrame", {
        Size = UDim2.new(1, -200, 1, -20),
        Position = UDim2.new(0, 190, 0, 10),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.TextDim,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true,
        Parent = bodyFrame
    })
    self.ContentWrapper = contentWrapper

    -- Khởi tạo Notification
    self:_InitNotifications()

    return self
end

-- ==========================================
-- TẠO TAB
-- ==========================================
function Library:AddTab(tabName)
    local tabBtn = Create("TextButton", {
        Text = "  " .. tabName,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Theme.Surface,
        TextColor3 = Theme.TextDim,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        Parent = self.Sidebar
    }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })

    local tabPage = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false,
        ScrollBarThickness = 0,
        Position = UDim2.new(0, 20, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = self.ContentWrapper
    }, {
        Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
    })

    tabBtn.MouseEnter:Connect(function() if self._currentTab ~= tabPage then Tween(tabBtn, 0.15, {BackgroundColor3 = Theme.SurfaceHover, TextColor3 = Theme.Text}) end end)
    tabBtn.MouseLeave:Connect(function() if self._currentTab ~= tabPage then Tween(tabBtn, 0.15, {BackgroundColor3 = Theme.Surface, TextColor3 = Theme.TextDim}) end end)

    tabBtn.MouseButton1Click:Connect(function()
        if self._currentTab == tabPage then return end
        if self._currentTab then
            local oldPage = self._currentTab
            Tween(oldPage, 0.2, {Position = UDim2.new(0, -20, 0, 0)})
            task.wait(0.2)
            oldPage.Visible = false
            oldPage.Position = UDim2.new(0, 20, 0, 0)
        end
        for _, child in pairs(self.Sidebar:GetChildren()) do
            if child:IsA("TextButton") then Tween(child, 0.15, {BackgroundColor3 = Theme.Surface, TextColor3 = Theme.TextDim}) end
        end
        Tween(tabBtn, 0.15, {BackgroundColor3 = Theme.SurfaceActive, TextColor3 = Theme.Accent})
        self._currentTab = tabPage
        tabPage.Position = UDim2.new(0, 20, 0, 0)
        tabPage.Visible = true
        Tween(tabPage, 0.3, {Position = UDim2.new(0, 0, 0, 0)})
    end)

    if not self._currentTab then
        self._currentTab = tabPage
        tabPage.Visible = true
        tabPage.Position = UDim2.new(0, 0, 0, 0)
        Tween(tabBtn, 0.15, {BackgroundColor3 = Theme.SurfaceActive, TextColor3 = Theme.Accent})
    end

    return tabPage
end

-- ==========================================
-- COMPONENTS (THÀNH PHẦN)
-- ==========================================

-- 1. SECTION (Phân vùng)
function Library:AddSection(parent, text)
    local section = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        Text = text:upper(),
        TextColor3 = Theme.TextDim,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = parent
    })
    return section
end

-- 2. BUTTON
function Library:AddButton(parent, title, callback)
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Theme.Surface, Text = title, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    btn.MouseEnter:Connect(function() Tween(btn, 0.15, {BackgroundColor3 = Theme.SurfaceHover}) end)
    btn.MouseLeave:Connect(function() Tween(btn, 0.15, {BackgroundColor3 = Theme.Surface}) end)
    btn.MouseButton1Click:Connect(function() if callback then callback() end end)
    return btn
end

-- 3. TOGGLE
function Library:AddToggle(parent, title, default, callback)
    local isOn = default or false
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local bg = Create("Frame", { Size = UDim2.new(0, 40, 0, 22), Position = UDim2.new(1, -55, 0.5, -11), BackgroundColor3 = isOn and Theme.Accent or Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    local dot = Create("Frame", { Size = UDim2.new(0, 18, 0, 18), Position = isOn and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9), BackgroundColor3 = Theme.Text, Parent = bg }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", Parent = frame })
    btn.MouseButton1Click:Connect(function()
        isOn = not isOn
        Tween(bg, 0.2, {BackgroundColor3 = isOn and Theme.Accent or Theme.Background})
        Tween(dot, 0.2, {Position = isOn and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)})
        if callback then callback(isOn) end
    end)
    return btn
end

-- 4. SLIDER
function Library:AddSlider(parent, title, min, max, default, callback)
    local currentValue = default or min
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 55), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 15, 0, 5), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local valLabel = Create("TextLabel", { Text = tostring(currentValue), Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, -15, 0, 5), BackgroundTransparency = 1, TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })
    local barBg = Create("Frame", { Size = UDim2.new(0.9, 0, 0, 6), Position = UDim2.new(0.05, 0, 0, 35), BackgroundColor3 = Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local fill = Create("Frame", { Size = UDim2.new((currentValue - min) / (max - min), 0, 1, 0), BackgroundColor3 = Theme.Accent, Parent = barBg }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local dragging = false
    barBg.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true end end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local percent = math.clamp((UserInputService:GetMouseLocation().X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
            currentValue = math.floor(min + (max - min) * percent)
            fill.Size = UDim2.new(percent, 0, 1, 0)
            valLabel.Text = tostring(currentValue)
            if callback then callback(currentValue) end
        end
    end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    return barBg
end

-- 5. KEYBIND (Gán phím)
function Library:AddKeybind(parent, title, defaultKey, callback)
    local key = defaultKey or Enum.KeyCode.F
    local isListening = false
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local keyBtn = Create("TextButton", { Text = key.Name, Size = UDim2.new(0, 80, 0, 24), Position = UDim2.new(1, -95, 0.5, -12), BackgroundColor3 = Theme.Background, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 12, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    
    keyBtn.MouseButton1Click:Connect(function()
        isListening = true
        keyBtn.Text = "..."
        keyBtn.TextColor3 = Theme.Accent
    end)
    
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if isListening then
            if input.KeyCode ~= Enum.KeyCode.Unknown then
                key = input.KeyCode
                keyBtn.Text = key.Name
                keyBtn.TextColor3 = Theme.Text
                isListening = false
                if callback then callback(key) end
            end
        else
            if input.KeyCode == key and callback then
                callback(key)
            end
        end
    end)
    return keyBtn
end

-- 6. DROPDOWN
function Library:AddDropdown(parent, title, options, default, callback)
    local isOpen = false
    local selected = default or (options and options[1])
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, ClipsDescendants = true, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local selectedLabel = Create("TextLabel", { Text = selected, Size = UDim2.new(0.5, 0, 0, 40), Position = UDim2.new(0.45, 0, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Accent, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", Parent = frame })
    
    local listFrame = Create("Frame", { Size = UDim2.new(1, -20, 0, 0), Position = UDim2.new(0, 10, 0, 45), BackgroundColor3 = Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    Create("UIListLayout", { Padding = UDim.new(0, 2), Parent = listFrame })
    
    for _, option in pairs(options) do
        local optionBtn = Create("TextButton", { Text = option, Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.Surface, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, Parent = listFrame }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }) })
        optionBtn.MouseButton1Click:Connect(function()
            selected = option; selectedLabel.Text = option; isOpen = false
            Tween(frame, 0.3, {Size = UDim2.new(1, 0, 0, 40)})
            if callback then callback(option) end
        end)
    end
    
    btn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and UDim2.new(1, 0, 0, 50 + (#options * 32)) or UDim2.new(1, 0, 0, 40)
        Tween(frame, 0.3, {Size = targetSize})
    end)
    return btn
end

-- 7. TEXTBOX
function Library:AddTextbox(parent, title, placeholder, callback)
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.5, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local box = Create("TextBox", { Size = UDim2.new(0.4, 0, 0, 28), Position = UDim2.new(0.55, 0, 0.5, -14), BackgroundColor3 = Theme.Background, Text = "", PlaceholderText = placeholder, PlaceholderColor3 = Theme.TextDim, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIPadding", { PaddingLeft = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    box.FocusLost:Connect(function(enterPressed) if enterPressed and callback then callback(box.Text) end end)
    return box
end

-- 8. COLOR PICKER (Full Map)
function Library:AddColorPicker(parent, title, defaultColor, callback)
    local currentColor = defaultColor or Color3.fromRGB(255, 0, 0)
    local h, s, v = Color3.toHSV(currentColor)
    local isOpen = false

    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, ClipsDescendants = true, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local colorDisplay = Create("Frame", { Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -75, 0.5, -12), BackgroundColor3 = currentColor, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", Parent = frame })

    local pickerArea = Create("Frame", { Size = UDim2.new(1, -20, 0, 180), Position = UDim2.new(0, 10, 0, 45), BackgroundColor3 = Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })

    -- Map vuông
    local map = Create("Frame", { Size = UDim2.new(1, -20, 0, 100), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Parent = pickerArea }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    Create("UIGradient", { Color = ColorSequence.new(Color3.new(1,1,1), Color3.new(1,1,1)), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}), Parent = map })
    Create("UIGradient", { Color = ColorSequence.new(Color3.new(0,0,0), Color3.new(0,0,0)), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)}), Rotation = 90, Parent = map })
    local mapKnob = Create("Frame", { Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(s, -6, 1-v, -6), BackgroundColor3 = Color3.new(1,1,1), Parent = map }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }), Create("UIStroke", { Color = Color3.new(0,0,0), Thickness = 1 }) })

    -- Hue Bar
    local hueBar = Create("Frame", { Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 125), Parent = pickerArea }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    Create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255,0,0), Color3.fromRGB(255,255,0), Color3.fromRGB(0,255,0), Color3.fromRGB(0,255,255), Color3.fromRGB(0,0,255), Color3.fromRGB(255,0,255), Color3.fromRGB(255,0,0)), Parent = hueBar })
    local hueKnob = Create("Frame", { Size = UDim2.new(0, 8, 1.5, 0), Position = UDim2.new(h, -4, -0.25, 0), BackgroundColor3 = Color3.new(1,1,1), Parent = hueBar }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }), Create("UIStroke", { Color = Color3.new(0,0,0), Thickness = 1 }) })

    local hexBox = Create("TextBox", { Size = UDim2.new(1, -20, 0, 24), Position = UDim2.new(0, 10, 0, 148), BackgroundColor3 = Theme.Surface, Text = string.format("#%02X%02X%02X", currentColor.R*255, currentColor.G*255, currentColor.B*255), TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, Parent = pickerArea }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })

    local function updateColor()
        currentColor = Color3.fromHSV(h, s, v)
        colorDisplay.BackgroundColor3 = currentColor
        map.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        hueKnob.Position = UDim2.new(h, -4, -0.25, 0)
        mapKnob.Position = UDim2.new(s, -6, 1-v, -6)
        hexBox.Text = string.format("#%02X%02X%02X", currentColor.R*255, currentColor.G*255, currentColor.B*255)
        if callback then callback(currentColor) end
    end

    local draggingMap = false
    map.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingMap = true end end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingMap and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            s = math.clamp((UserInputService:GetMouseLocation().X - map.AbsolutePosition.X) / map.AbsoluteSize.X, 0, 1)
            v = math.clamp(1 - ((UserInputService:GetMouseLocation().Y - map.AbsolutePosition.Y) / map.AbsoluteSize.Y), 0, 1)
            updateColor()
        end
    end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingMap = false end end)

    local draggingHue = false
    hueBar.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingHue = true end end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingHue and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            h = math.clamp((UserInputService:GetMouseLocation().X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
            updateColor()
        end
    end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingHue = false end end)

    btn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and UDim2.new(1, 0, 0, 235) or UDim2.new(1, 0, 0, 40)
        Tween(frame, 0.3, {Size = targetSize})
    end)
    return btn
end

-- ==========================================
-- NOTIFICATION & UTILS
-- ==========================================
function Library:_InitNotifications()
    local notifFrame = Create("Frame", {
        Size = UDim2.new(0, 250, 1, -20),
        Position = UDim2.new(1, -260, 0, 10),
        BackgroundTransparency = 1,
        Parent = self.ScreenGui
    }, {
        Create("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder })
    })
    self.NotifFrame = notifFrame
end

function Library:Notify(title, text, duration)
    local notif = Create("Frame", { Size = UDim2.new(1, 0, 0, 60), BackgroundColor3 = Theme.Surface, Parent = self.NotifFrame }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 8), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = notif })
    Create("TextLabel", { Text = text, Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 28), BackgroundTransparency = 1, TextColor3 = Theme.TextDim, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = notif })
    
    notif.Position = UDim2.new(1, 0, 0, 0)
    Tween(notif, 0.4, {Position = UDim2.new(0, 0, 0, 0)})
    
    task.delay(duration or 3, function()
        Tween(notif, 0.4, {Position = UDim2.new(1, 0, 0, 0)})
        task.wait(0.4)
        notif:Destroy()
    end)
end

function Library:_MakeDraggable(frame, dragFrame)
    local dragging, dragInput, dragStart, startPos
    dragFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = frame.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    dragFrame.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

return Library
