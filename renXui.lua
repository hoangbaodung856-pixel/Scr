--[[
    ULTIMATE UI LIBRARY (V5)
    Phong cách: Midnight Glass
    Tác giả: (Tùy chỉnh)
--]]

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Library = {}
Library.__index = Library

-- ==========================================
-- THEME & UTILS
-- ==========================================
local Theme = {
    Background = Color3.fromRGB(18, 18, 22),
    Surface = Color3.fromRGB(26, 26, 32),
    SurfaceHover = Color3.fromRGB(36, 36, 44),
    SurfaceActive = Color3.fromRGB(45, 45, 55),
    Accent = Color3.fromRGB(138, 43, 226), 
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
    local t = TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- ==========================================
-- KHỞI TẠO CỬA SỔ
-- ==========================================
function Library:CreateWindow(config)
    local self = setmetatable({}, Library)
    self._minimized = false
    self._currentTab = nil
    self._configName = config.ConfigName or "UI_Config.json"
    self._flags = {}
    self._elements = {}

    local screenGui = Create("ScreenGui", { Name = "UltimateUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
    self.ScreenGui = screenGui

    local mainFrame = Create("Frame", { Size = UDim2.new(0, 640, 0, 480), Position = UDim2.new(0.5, -320, 0.5, -240), BackgroundColor3 = Theme.Background, BorderSizePixel = 0, Active = true, ClipsDescendants = true, Parent = screenGui }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 12) }),
        Create("UIStroke", { Color = Theme.Stroke, Thickness = 1.5 })
    })
    self.MainFrame = mainFrame

    local topBar = Create("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, Parent = mainFrame })
    
    -- Logo & Title
    Create("TextLabel", { Text = " ⚡ " .. (config.Title or "Ultimate UI"), Size = UDim2.new(0, 300, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Parent = topBar })

    local btnMin = Create("TextButton", { Text = "—", Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(1, -80, 0.5, -16), BackgroundColor3 = Theme.Surface, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, AutoButtonColor = false, Parent = topBar }, {Create("UICorner", {CornerRadius = UDim.new(0, 6)})})
    local btnClose = Create("TextButton", { Text = "✕", Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(1, -40, 0.5, -16), BackgroundColor3 = Theme.Surface, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, AutoButtonColor = false, Parent = topBar }, {Create("UICorner", {CornerRadius = UDim.new(0, 6)})})

    btnMin.MouseEnter:Connect(function() Tween(btnMin, 0.15, {BackgroundColor3 = Theme.SurfaceHover}) end)
    btnMin.MouseLeave:Connect(function() Tween(btnMin, 0.15, {BackgroundColor3 = Theme.Surface}) end)
    btnClose.MouseEnter:Connect(function() Tween(btnClose, 0.15, {BackgroundColor3 = Color3.fromRGB(255, 75, 75)}) end)
    btnClose.MouseLeave:Connect(function() Tween(btnClose, 0.15, {BackgroundColor3 = Theme.Surface}) end)

    self:_MakeDraggable(mainFrame, topBar)

    local bodyFrame = Create("Frame", { Size = UDim2.new(1, 0, 1, -50), Position = UDim2.new(0, 0, 0, 50), BackgroundTransparency = 1, Parent = mainFrame })

    btnMin.MouseButton1Click:Connect(function()
        self._minimized = not self._minimized
        if self._minimized then
            Tween(mainFrame, 0.3, {Size = UDim2.new(0, 640, 0, 50)})
            task.wait(0.15)
            bodyFrame.Visible = false
        else
            bodyFrame.Visible = true
            Tween(mainFrame, 0.3, {Size = UDim2.new(0, 640, 0, 480)})
        end
    end)

    btnClose.MouseButton1Click:Connect(function()
        Tween(mainFrame, 0.2, {Size = UDim2.new(0, 0, 0, 0)})
        task.wait(0.2)
        screenGui:Destroy()
    end)

    local sidebar = Create("Frame", { Size = UDim2.new(0, 180, 1, -20), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Theme.Surface, Parent = bodyFrame }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
        Create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
    })
    self.Sidebar = sidebar

    local contentWrapper = Create("ScrollingFrame", { Size = UDim2.new(1, -210, 1, -20), Position = UDim2.new(0, 200, 0, 10), BackgroundTransparency = 1, ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Stroke, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ClipsDescendants = true, Parent = bodyFrame })
    self.ContentWrapper = contentWrapper

    self:_InitNotifications()
    self:_LoadConfig()

    return self
end

-- ==========================================
-- CÁC THÀNH PHẦN CƠ BẢN (CORE)
-- ==========================================

function Library:AddTab(tabName)
    local tabBtn = Create("TextButton", { Text = "  " .. tabName, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.Surface, TextColor3 = Theme.TextDim, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, Parent = self.Sidebar }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })
    local tabPage = Create("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, ScrollBarThickness = 0, Position = UDim2.new(0, 20, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = self.ContentWrapper }, { Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })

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
        for _, child in pairs(self.Sidebar:GetChildren()) do if child:IsA("TextButton") then Tween(child, 0.15, {BackgroundColor3 = Theme.Surface, TextColor3 = Theme.TextDim}) end end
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

-- 1. Section (Tiêu đề nhóm)
function Library:AddSection(parent, text)
    return Create("TextLabel", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = text:upper(), TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = parent })
end

-- 2. Button
function Library:AddButton(parent, title, callback)
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Theme.Surface, Text = title, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    btn.MouseEnter:Connect(function() Tween(btn, 0.15, {BackgroundColor3 = Theme.SurfaceHover}) end)
    btn.MouseLeave:Connect(function() Tween(btn, 0.15, {BackgroundColor3 = Theme.Surface}) end)
    btn.MouseButton1Click:Connect(function() if callback then callback() end end)
    return btn
end

-- 3. Toggle
function Library:AddToggle(parent, title, default, callback)
    local isOn = default or false
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local bg = Create("Frame", { Size = UDim2.new(0, 40, 0, 22), Position = UDim2.new(1, -55, 0.5, -11), BackgroundColor3 = isOn and Theme.Accent or Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    local dot = Create("Frame", { Size = UDim2.new(0, 18, 0, 18), Position = isOn and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9), BackgroundColor3 = Theme.Text, Parent = bg }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", Parent = frame })
    
    local function setState(state)
        isOn = state
        Tween(bg, 0.2, {BackgroundColor3 = isOn and Theme.Accent or Theme.Background})
        Tween(dot, 0.2, {Position = isOn and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)})
        if callback then callback(isOn) end
    end

    btn.MouseButton1Click:Connect(function() setState(not isOn) end)
    return {Set = setState, Get = function() return isOn end, Instance = frame}
end

-- 4. Slider
function Library:AddSlider(parent, title, min, max, default, callback)
    local currentValue = default or min
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 55), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 15, 0, 5), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local valLabel = Create("TextLabel", { Text = tostring(currentValue), Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, -15, 0, 5), BackgroundTransparency = 1, TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })
    local barBg = Create("Frame", { Size = UDim2.new(0.9, 0, 0, 6), Position = UDim2.new(0.05, 0, 0, 35), BackgroundColor3 = Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local fill = Create("Frame", { Size = UDim2.new((currentValue - min) / (max - min), 0, 1, 0), BackgroundColor3 = Theme.Accent, Parent = barBg }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    
    local dragging = false
    local function update(input)
        local percent = math.clamp((input.Position.X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
        currentValue = math.floor(min + (max - min) * percent)
        fill.Size = UDim2.new(percent, 0, 1, 0)
        valLabel.Text = tostring(currentValue)
        if callback then callback(currentValue) end
    end

    barBg.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; update(input) end end)
    barBg.InputChanged:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    return barBg
end

-- 5. Label / Paragraph
function Library:AddLabel(parent, text, wrap)
    return Create("TextLabel", { Size = UDim2.new(1, 0, 0, wrap and 40 or 20), BackgroundTransparency = 1, Text = text, TextColor3 = Theme.TextDim, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = wrap or false, Parent = parent })
end

-- ==========================================
-- CÁC THÀNH PHẦN NÂNG CAO (ADVANCED)
-- ==========================================

-- 6. Textbox
function Library:AddTextbox(parent, title, placeholder, defaultText, callback)
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.5, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local box = Create("TextBox", { Size = UDim2.new(0.4, 0, 0, 28), Position = UDim2.new(0.55, 0, 0.5, -14), BackgroundColor3 = Theme.Background, Text = defaultText or "", PlaceholderText = placeholder or "...", PlaceholderColor3 = Theme.TextDim, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIPadding", { PaddingLeft = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    box.FocusLost:Connect(function(enterPressed) if enterPressed and callback then callback(box.Text) end end)
    return box
end

-- 7. Keybind
function Library:AddKeybind(parent, title, defaultKey, callback)
    local key = defaultKey or Enum.KeyCode.F
    local isListening = false
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local keyBtn = Create("TextButton", { Text = key.Name, Size = UDim2.new(0, 80, 0, 24), Position = UDim2.new(1, -95, 0.5, -12), BackgroundColor3 = Theme.Background, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 12, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    
    keyBtn.MouseButton1Click:Connect(function() isListening = true; keyBtn.Text = "..."; keyBtn.TextColor3 = Theme.Accent end)
    
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if isListening then
            if input.KeyCode ~= Enum.KeyCode.Unknown then
                key = input.KeyCode; keyBtn.Text = key.Name; keyBtn.TextColor3 = Theme.Text; isListening = false
                if callback then callback(key) end
            end
        else
            if input.KeyCode == key and callback then callback(key) end
        end
    end)
    return keyBtn
end

-- 8. Dropdown (Tùy chọn đơn)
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

-- 9. Multi Dropdown (Tùy chọn nhiều)
function Library:AddMultiDropdown(parent, title, options, default, callback)
    local isOpen = false
    local selected = default or {}
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, ClipsDescendants = true, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.6, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    
    local selectedCountLabel = Create("TextLabel", { Text = tostring(#selected) .. " Đã chọn", Size = UDim2.new(0.4, 0, 0, 40), Position = UDim2.new(0.6, 0, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Accent, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", Parent = frame })
    local listFrame = Create("Frame", { Size = UDim2.new(1, -20, 0, 0), Position = UDim2.new(0, 10, 0, 45), BackgroundColor3 = Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    Create("UIListLayout", { Padding = UDim.new(0, 2), Parent = listFrame })
    
    for _, option in pairs(options) do
        local isSelected = table.find(selected, option) ~= nil
        local optionBtn = Create("TextButton", { Text = (isSelected and "✓ " or "") .. option, Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = isSelected and Theme.SurfaceActive or Theme.Surface, TextColor3 = isSelected and Theme.Accent or Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = listFrame }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }), Create("UIPadding", { PaddingLeft = UDim.new(0, 8) }) })
        
        optionBtn.MouseButton1Click:Connect(function()
            local index = table.find(selected, option)
            if index then
                table.remove(selected, index)
                optionBtn.Text = option
                optionBtn.BackgroundColor3 = Theme.Surface
                optionBtn.TextColor3 = Theme.Text
            else
                table.insert(selected, option)
                optionBtn.Text = "✓ " .. option
                optionBtn.BackgroundColor3 = Theme.SurfaceActive
                optionBtn.TextColor3 = Theme.Accent
            end
            selectedCountLabel.Text = tostring(#selected) .. " Đã chọn"
            if callback then callback(selected) end
        end)
    end
    
    btn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and UDim2.new(1, 0, 0, 50 + (#options * 32)) or UDim2.new(1, 0, 0, 40)
        Tween(frame, 0.3, {Size = targetSize})
    end)
    return btn
end

-- 10. Full Color Picker (Map + Hue)
function Library:AddColorPicker(parent, title, defaultColor, callback)
    local currentColor = defaultColor or Color3.fromRGB(255, 0, 0)
    local h, s, v = Color3.toHSV(currentColor)
    local isOpen = false

    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Surface, ClipsDescendants = true, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local colorDisplay = Create("Frame", { Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -75, 0.5, -12), BackgroundColor3 = currentColor, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", Parent = frame })

    local pickerArea = Create("Frame", { Size = UDim2.new(1, -20, 0, 180), Position = UDim2.new(0, 10, 0, 45), BackgroundColor3 = Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })

    local map = Create("Frame", { Size = UDim2.new(1, -20, 0, 100), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Parent = pickerArea }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    Create("UIGradient", { Color = ColorSequence.new(Color3.new(1,1,1), Color3.new(1,1,1)), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}), Parent = map })
    Create("UIGradient", { Color = ColorSequence.new(Color3.new(0,0,0), Color3.new(0,0,0)), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)}), Rotation = 90, Parent = map })
    local mapKnob = Create("Frame", { Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(s, -6, 1-v, -6), BackgroundColor3 = Color3.new(1,1,1), Parent = map }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }), Create("UIStroke", { Color = Color3.new(0,0,0), Thickness = 1 }) })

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
    map.InputChanged:Connect(function(input) if draggingMap and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then s = math.clamp((input.Position.X - map.AbsolutePosition.X) / map.AbsoluteSize.X, 0, 1); v = math.clamp(1 - ((input.Position.Y - map.AbsolutePosition.Y) / map.AbsoluteSize.Y), 0, 1); updateColor() end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingMap = false end end)

    local draggingHue = false
    hueBar.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingHue = true end end)
    hueBar.InputChanged:Connect(function(input) if draggingHue and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then h = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1); updateColor() end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingHue = false end end)

    btn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and UDim2.new(1, 0, 0, 235) or UDim2.new(1, 0, 0, 40)
        Tween(frame, 0.3, {Size = targetSize})
    end)
    return btn
end

-- 11. Progress Bar
function Library:AddProgressBar(parent, title, defaultPercent)
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 45), BackgroundColor3 = Theme.Surface, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 15, 0, 5), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    
    local barBg = Create("Frame", { Size = UDim2.new(0.9, 0, 0, 8), Position = UDim2.new(0.05, 0, 0, 28), BackgroundColor3 = Theme.Background, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local fill = Create("Frame", { Size = UDim2.new((defaultPercent or 0) / 100, 0, 1, 0), BackgroundColor3 = Theme.Accent, Parent = barBg }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    
    local function setProgress(percent)
        percent = math.clamp(percent, 0, 100)
        Tween(fill, 0.3, {Size = UDim2.new(percent / 100, 0, 1, 0)})
    end
    return {Set = setProgress, Instance = frame}
end

-- ==========================================
-- THÔNG BÁO (NOTIFICATION) & HỘP THOẠI (DIALOG)
-- ==========================================
function Library:_InitNotifications()
    self.NotifFrame = Create("Frame", { Size = UDim2.new(0, 280, 1, -20), Position = UDim2.new(1, -290, 0, 10), BackgroundTransparency = 1, Parent = self.ScreenGui }, {
        Create("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder })
    })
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

function Library:ShowDialog(title, text, confirmText, cancelText, onConfirm, onCancel)
    local overlay = Create("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.5, Text = "", AutoButtonColor = false, Parent = self.ScreenGui })
    local dialog = Create("Frame", { Size = UDim2.new(0, 300, 0, 150), Position = UDim2.new(0.5, -150, 0.5, -75), BackgroundColor3 = Theme.Surface, Parent = overlay }, { Create("UICorner", { CornerRadius = UDim.new(0, 10) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    
    Create("TextLabel", { Text = title, Size = UDim2.new(1, -20, 0, 30), Position = UDim2.new(0, 10, 0, 10), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, Parent = dialog })
    Create("TextLabel", { Text = text, Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 40), BackgroundTransparency = 1, TextColor3 = Theme.TextDim, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = dialog })
    
    local btnConfirm = Create("TextButton", { Text = confirmText or "Xác nhận", Size = UDim2.new(0, 100, 0, 32), Position = UDim2.new(1, -110, 1, -42), BackgroundColor3 = Theme.Accent, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 12, Parent = dialog }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    local btnCancel = Create("TextButton", { Text = cancelText or "Hủy", Size = UDim2.new(0, 100, 0, 32), Position = UDim2.new(1, -220, 1, -42), BackgroundColor3 = Theme.Background, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 12, Parent = dialog }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    
    btnConfirm.MouseButton1Click:Connect(function() if onConfirm then onConfirm() end; overlay:Destroy() end)
    btnCancel.MouseButton1Click:Connect(function() if onCancel then onCancel() end; overlay:Destroy() end)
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
