--[[
    REN FLUENT UI (V2)
    Tác giả: Tùy chỉnh bởi bạn
    Sử dụng: local Library = loadstring(game:HttpGet("LINK_RAW_CUA_BAN"))()
--]]

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Library = {}
Library.__index = Library

-- ==========================================
-- HỆ THỐNG THEME (Màu sắc & Hiệu ứng)
-- ==========================================
local Theme = {
    Background = Color3.fromRGB(18, 18, 22),     -- Nền chính
    Sidebar = Color3.fromRGB(22, 22, 28),        -- Nền sidebar
    Element = Color3.fromRGB(30, 30, 38),        -- Nền các nút
    ElementHover = Color3.fromRGB(40, 40, 50),   -- Nền khi hover
    Accent = Color3.fromRGB(88, 101, 242),       -- Màu chủ đạo (Discord Blue)
    Text = Color3.fromRGB(240, 240, 245),        -- Màu chữ chính
    TextDim = Color3.fromRGB(140, 140, 155),     -- Màu chữ phụ
    Stroke = Color3.fromRGB(45, 45, 55)          -- Màu viền
}

-- Hàm tạo Instance nhanh
local function Create(className, props, children)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do inst[k] = v end
    for _, child in pairs(children or {}) do child.Parent = inst end
    return inst
end

-- Hàm Tween (Hiệu ứng mượt)
local function Tween(inst, time, props)
    local tweenInfo = TweenInfo.new(time, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local tween = TweenService:Create(inst, tweenInfo, props)
    tween:Play()
    return tween
end

-- ==========================================
-- KHỞI TẠO CỬA SỔ CHÍNH
-- ==========================================
function Library:CreateWindow(config)
    local self = setmetatable({}, Library)
    self._minimized = false
    self._tabs = {}
    self._currentTab = nil
    self._connections = {}

    local screenGui = Create("ScreenGui", {
        Name = "RenFluentUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    })
    self.ScreenGui = screenGui

    -- Khung chính (Có hiệu ứng đổ bóng)
    local mainFrame = Create("Frame", {
        Size = UDim2.new(0, 580, 0, 420),
        Position = UDim2.new(0.5, -290, 0.5, -210),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Active = true,
        Parent = screenGui
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 })
    })
    self.MainFrame = mainFrame

    -- Thanh tiêu đề (TopBar)
    local topBar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundTransparency = 1,
        Parent = mainFrame
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) })
    })

    Create("TextLabel", {
        Text = config.Title or "Ren UI Library",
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
    local btnMin = Create("TextButton", { Text = "—", Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(1, -80, 0.5, -16), BackgroundColor3 = Theme.Element, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 14, Parent = topBar }, {Create("UICorner", {CornerRadius = UDim.new(0, 8)})})
    local btnClose = Create("TextButton", { Text = "✕", Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(1, -40, 0.5, -16), BackgroundColor3 = Theme.Element, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, TextSize = 14, Parent = topBar }, {Create("UICorner", {CornerRadius = UDim.new(0, 8)})})

    -- Hover Effects
    btnMin.MouseEnter:Connect(function() Tween(btnMin, 0.15, {BackgroundColor3 = Theme.ElementHover}) end)
    btnMin.MouseLeave:Connect(function() Tween(btnMin, 0.15, {BackgroundColor3 = Theme.Element}) end)
    btnClose.MouseEnter:Connect(function() Tween(btnClose, 0.15, {BackgroundColor3 = Color3.fromRGB(235, 60, 60)}) end)
    btnClose.MouseLeave:Connect(function() Tween(btnClose, 0.15, {BackgroundColor3 = Theme.Element}) end)

    self:_MakeDraggable(mainFrame, topBar)

    -- Minimize Logic
    btnMin.MouseButton1Click:Connect(function()
        self._minimized = not self._minimized
        local targetSize = self._minimized and UDim2.new(0, 580, 0, 50) or UDim2.new(0, 580, 0, 420)
        Tween(mainFrame, 0.3, {Size = targetSize})
    end)

    -- Close Logic
    btnClose.MouseButton1Click:Connect(function()
        Tween(mainFrame, 0.2, {Size = UDim2.new(0, 0, 0, 0)})
        task.wait(0.2)
        screenGui:Destroy()
    end)

    -- Sidebar (Menu bên trái)
    local sidebar = Create("Frame", {
        Size = UDim2.new(0, 170, 1, -65),
        Position = UDim2.new(0, 15, 0, 55),
        BackgroundColor3 = Theme.Sidebar,
        Parent = mainFrame
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
        Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
        Create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
    })
    self.Sidebar = sidebar

    -- Vùng nội dung (Bên phải)
    local contentWrapper = Create("Frame", {
        Size = UDim2.new(1, -200, 1, -65),
        Position = UDim2.new(0, 185, 0, 55),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = mainFrame
    })
    self.ContentWrapper = contentWrapper

    return self
end

-- ==========================================
-- TẠO TAB (Animation Trượt Mượt)
-- ==========================================
function Library:AddTab(tabName)
    local tabBtn = Create("TextButton", {
        Text = "  " .. tabName,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Theme.Background,
        TextColor3 = Theme.TextDim,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        Parent = self.Sidebar
    }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })

    local tabPage = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.TextDim,
        Position = UDim2.new(0, 20, 0, 0),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = self.ContentWrapper
    }, {
        Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
        Create("UIPadding", { PaddingBottom = UDim.new(0, 10) })
    })

    tabBtn.MouseEnter:Connect(function()
        if self._currentTab ~= tabPage then Tween(tabBtn, 0.15, {BackgroundColor3 = Theme.Element, TextColor3 = Theme.Text}) end
    end)
    tabBtn.MouseLeave:Connect(function()
        if self._currentTab ~= tabPage then Tween(tabBtn, 0.15, {BackgroundColor3 = Theme.Background, TextColor3 = Theme.TextDim}) end
    end)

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
            if child:IsA("TextButton") then
                Tween(child, 0.15, {BackgroundColor3 = Theme.Background, TextColor3 = Theme.TextDim})
            end
        end
        Tween(tabBtn, 0.15, {BackgroundColor3 = Theme.Element, TextColor3 = Theme.Accent})

        self._currentTab = tabPage
        tabPage.Position = UDim2.new(0, 20, 0, 0)
        tabPage.Visible = true
        Tween(tabPage, 0.3, {Position = UDim2.new(0, 0, 0, 0)})
    end)

    if not self._currentTab then
        self._currentTab = tabPage
        tabPage.Visible = true
        tabPage.Position = UDim2.new(0, 0, 0, 0)
        Tween(tabBtn, 0.15, {BackgroundColor3 = Theme.Element, TextColor3 = Theme.Accent})
    end

    return tabPage
end

-- ==========================================
-- CÁC COMPONENTS (THÀNH PHẦN)
-- ==========================================

-- 1. BUTTON
function Library:AddButton(parent, title, callback)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.Element,
        Text = title,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        AutoButtonColor = false,
        Parent = parent
    }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })

    btn.MouseEnter:Connect(function() Tween(btn, 0.15, {BackgroundColor3 = Theme.ElementHover}) end)
    btn.MouseLeave:Connect(function() Tween(btn, 0.15, {BackgroundColor3 = Theme.Element}) end)
    btn.MouseButton1Click:Connect(function() 
        Tween(btn, 0.1, {Size = UDim2.new(0.98, 0, 0, 38)})
        task.wait(0.1)
        Tween(btn, 0.1, {Size = UDim2.new(1, 0, 0, 38)})
        if callback then callback() end 
    end)
    return btn
end

-- 2. TOGGLE
function Library:AddToggle(parent, title, default, callback)
    local isOn = default or false
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Element, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    
    local bg = Create("Frame", { Size = UDim2.new(0, 36, 0, 20), Position = UDim2.new(1, -50, 0.5, -10), BackgroundColor3 = isOn and Theme.Accent or Theme.Sidebar, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local dot = Create("Frame", { Size = UDim2.new(0, 16, 0, 16), Position = isOn and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = Theme.Text, Parent = bg }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", Parent = frame })
    
    btn.MouseButton1Click:Connect(function()
        isOn = not isOn
        Tween(bg, 0.2, {BackgroundColor3 = isOn and Theme.Accent or Theme.Sidebar})
        Tween(dot, 0.2, {Position = isOn and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)})
        if callback then callback(isOn) end
    end)
    return btn
end

-- 3. SLIDER
function Library:AddSlider(parent, title, min, max, default, callback)
    local currentValue = default or min
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 55), BackgroundColor3 = Theme.Element, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    
    Create("TextLabel", { Text = title, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 15, 0, 5), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    local valLabel = Create("TextLabel", { Text = tostring(currentValue), Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, -15, 0, 5), BackgroundTransparency = 1, TextColor3 = Theme.TextDim, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })

    local barBg = Create("Frame", { Size = UDim2.new(0.9, 0, 0, 6), Position = UDim2.new(0.05, 0, 0, 35), BackgroundColor3 = Theme.Sidebar, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    local fill = Create("Frame", { Size = UDim2.new((currentValue - min) / (max - min), 0, 1, 0), BackgroundColor3 = Theme.Accent, Parent = barBg }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

    local dragging = false
    barBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local percent = math.clamp((UserInputService:GetMouseLocation().X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
            currentValue = math.floor(min + (max - min) * percent)
            fill.Size = UDim2.new(percent, 0, 1, 0)
            valLabel.Text = tostring(currentValue)
            if callback then callback(currentValue) end
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    return barBg
end

-- 4. COLOR PICKER (Bản nâng cấp)
function Library:AddColorPicker(parent, title, defaultColor, callback)
    local currentColor = defaultColor or Color3.fromRGB(255, 255, 255)
    local isOpen = false
    
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Element, ClipsDescendants = true, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    
    local colorDisplay = Create("Frame", { Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -75, 0.5, -12), BackgroundColor3 = currentColor, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }) })
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", Parent = frame })

    local pickerArea = Create("Frame", { Size = UDim2.new(1, -20, 0, 60), Position = UDim2.new(0, 10, 0, 45), BackgroundColor3 = Theme.Sidebar, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    
    local hueBar = Create("Frame", { Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 10), Parent = pickerArea }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    Create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255,0,0), Color3.fromRGB(255,255,0), Color3.fromRGB(0,255,0), Color3.fromRGB(0,255,255), Color3.fromRGB(0,0,255), Color3.fromRGB(255,0,255), Color3.fromRGB(255,0,0)), Parent = hueBar })
    
    local hueKnob = Create("Frame", { Size = UDim2.new(0, 8, 1.5, 0), Position = UDim2.new(0, 0, -0.25, 0), BackgroundColor3 = Theme.Text, Parent = hueBar }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })

    local hueDragging = false
    hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hueDragging = true end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if hueDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local percent = math.clamp((UserInputService:GetMouseLocation().X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
            hueKnob.Position = UDim2.new(percent, -4, -0.25, 0)
            currentColor = Color3.fromHSV(percent, 1, 1)
            colorDisplay.BackgroundColor3 = currentColor
            if callback then callback(currentColor) end
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hueDragging = false end
    end)

    btn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and UDim2.new(1, 0, 0, 115) or UDim2.new(1, 0, 0, 40)
        Tween(frame, 0.3, {Size = targetSize})
    end)
    
    return btn
end

-- 5. DROPDOWN (Menu thả xuống)
function Library:AddDropdown(parent, title, options, default, callback)
    local isOpen = false
    local selected = default or (options and options[1])
    
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Element, ClipsDescendants = true, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    
    local selectedLabel = Create("TextLabel", { Text = selected, Size = UDim2.new(0.5, 0, 0, 40), Position = UDim2.new(0.45, 0, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.TextDim, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })
    
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", Parent = frame })
    
    local listFrame = Create("Frame", { Size = UDim2.new(1, -20, 0, 0), Position = UDim2.new(0, 10, 0, 45), BackgroundColor3 = Theme.Sidebar, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    Create("UIListLayout", { Padding = UDim.new(0, 2), Parent = listFrame })
    
    for _, option in pairs(options) do
        local optionBtn = Create("TextButton", { Text = option, Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.Element, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, Parent = listFrame }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }) })
        optionBtn.MouseButton1Click:Connect(function()
            selected = option
            selectedLabel.Text = option
            isOpen = false
            Tween(frame, 0.3, {Size = UDim2.new(1, 0, 0, 40)})
            if callback then callback(option) end
        end)
    end
    
    btn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and UDim2.new(1, 0, 0, 45 + (#options * 32)) or UDim2.new(1, 0, 0, 40)
        Tween(frame, 0.3, {Size = targetSize})
    end)
    
    return btn
end

-- 6. TEXTBOX (Ô nhập liệu)
function Library:AddTextbox(parent, title, placeholder, callback)
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Element, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.5, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    
    local box = Create("TextBox", { Size = UDim2.new(0.4, 0, 0, 28), Position = UDim2.new(0.55, 0, 0.5, -14), BackgroundColor3 = Theme.Sidebar, Text = "", PlaceholderText = placeholder, PlaceholderColor3 = Theme.TextDim, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }), Create("UIPadding", { PaddingLeft = UDim.new(0, 8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
    
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed and callback then callback(box.Text) end
    end)
    return box
end

-- 7. LABEL (Đoạn văn bản)
function Library:AddLabel(parent, text)
    local label = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.TextDim,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Parent = parent
    })
    return label
end

-- Hàm kéo thả
function Library:_MakeDraggable(frame, dragFrame)
    local dragging, dragInput, dragStart, startPos
    dragFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = frame.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    dragFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

return Library
