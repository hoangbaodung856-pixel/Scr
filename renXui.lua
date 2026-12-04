--[[
    MY FLUENT UI LIBRARY
    Tác giả: (Tên của bạn)
    Sử dụng: local UI = loadstring(game:HttpGet("LINK_RAW_CUA_BAN"))()
--]]

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Library = {}
Library.__index = Library

-- Bảng màu (Theme)
local Theme = {
    Background = Color3.fromRGB(20, 20, 25),
    Sidebar = Color3.fromRGB(28, 28, 34),
    Element = Color3.fromRGB(38, 38, 45),
    ElementHover = Color3.fromRGB(48, 48, 56),
    Accent = Color3.fromRGB(0, 122, 255),
    Text = Color3.fromRGB(255, 255, 255),
    TextDim = Color3.fromRGB(150, 150, 160)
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
    TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

-- ==========================================
-- KHỞI TẠO CỬA SỔ CHÍNH
-- ==========================================
function Library:CreateWindow(config)
    local self = setmetatable({}, Library)
    self._minimized = false
    self._tabs = {}
    self._currentTab = nil

    local screenGui = Create("ScreenGui", {
        Name = "MyUI_Library",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    })
    self.ScreenGui = screenGui

    -- Khung chính
    local mainFrame = Create("Frame", {
        Size = UDim2.new(0, 550, 0, 380),
        Position = UDim2.new(0.5, -275, 0.5, -190),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Active = true,
        Parent = screenGui
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Create("UIStroke", { Color = Color3.fromRGB(60, 60, 70), Thickness = 1 })
    })
    self.MainFrame = mainFrame

    -- Thanh tiêu đề
    local topBar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 45),
        BackgroundTransparency = 1,
        Parent = mainFrame
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) })
    })

    Create("TextLabel", {
        Text = config.Title or "UI Library",
        Size = UDim2.new(0, 200, 1, 0),
        Position = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = topBar
    })

    -- Nút Minimize & Close
    local btnMin = Create("TextButton", { Text = "—", Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -70, 0.5, -15), BackgroundColor3 = Theme.Element, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, Parent = topBar }, {Create("UICorner", {CornerRadius = UDim.new(0, 6)})})
    local btnClose = Create("TextButton", { Text = "✕", Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -35, 0.5, -15), BackgroundColor3 = Theme.Element, TextColor3 = Theme.Text, Font = Enum.Font.GothamBold, Parent = topBar }, {Create("UICorner", {CornerRadius = UDim.new(0, 6)})})

    btnMin.MouseEnter:Connect(function() Tween(btnMin, 0.1, {BackgroundColor3 = Theme.ElementHover}) end)
    btnMin.MouseLeave:Connect(function() Tween(btnMin, 0.1, {BackgroundColor3 = Theme.Element}) end)
    btnClose.MouseEnter:Connect(function() Tween(btnClose, 0.1, {BackgroundColor3 = Color3.fromRGB(255, 75, 75)}) end)
    btnClose.MouseLeave:Connect(function() Tween(btnClose, 0.1, {BackgroundColor3 = Theme.Element}) end)

    -- Xử lý kéo thả
    self:_MakeDraggable(mainFrame, topBar)

    -- Xử lý Minimize
    btnMin.MouseButton1Click:Connect(function()
        self._minimized = not self._minimized
        local targetSize = self._minimized and UDim2.new(0, 550, 0, 45) or UDim2.new(0, 550, 0, 380)
        Tween(mainFrame, 0.3, {Size = targetSize})
    end)

    -- Xử lý Close
    btnClose.MouseButton1Click:Connect(function()
        Tween(mainFrame, 0.2, {Size = UDim2.new(0, 0, 0, 0)})
        task.wait(0.2)
        screenGui:Destroy()
    end)

    -- Sidebar
    local sidebar = Create("Frame", {
        Size = UDim2.new(0, 160, 1, -55),
        Position = UDim2.new(0, 10, 0, 50),
        BackgroundColor3 = Theme.Sidebar,
        Parent = mainFrame
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
        Create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }),
        Create("UIPadding", { PaddingTop = UDim.new(0, 10) })
    })
    self.Sidebar = sidebar

    -- Vùng nội dung
    local contentWrapper = Create("Frame", {
        Size = UDim2.new(1, -180, 1, -55),
        Position = UDim2.new(0, 170, 0, 50),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = mainFrame
    })
    self.ContentWrapper = contentWrapper

    return self
end

-- ==========================================
-- TẠO TAB (Có Animation Trượt)
-- ==========================================
function Library:AddTab(tabName)
    local tabBtn = Create("TextButton", {
        Text = "  " .. tabName,
        Size = UDim2.new(1, -20, 0, 35),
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
        Position = UDim2.new(0, 20, 0, 0), -- Bắt đầu lệch sang phải 20px
        Parent = self.ContentWrapper
    }, { Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })

    -- Hiệu ứng Hover
    tabBtn.MouseEnter:Connect(function()
        if self._currentTab ~= tabPage then Tween(tabBtn, 0.1, {BackgroundColor3 = Theme.Element, TextColor3 = Theme.Text}) end
    end)
    tabBtn.MouseLeave:Connect(function()
        if self._currentTab ~= tabPage then Tween(tabBtn, 0.1, {BackgroundColor3 = Theme.Background, TextColor3 = Theme.TextDim}) end
    end)

    -- Sự kiện chuyển Tab (Có Animation)
    tabBtn.MouseButton1Click:Connect(function()
        if self._currentTab == tabPage then return end
        
        -- Ẩn tab cũ (Trượt sang trái)
        if self._currentTab then
            local oldPage = self._currentTab
            Tween(oldPage, 0.2, {Position = UDim2.new(0, -20, 0, 0), BackgroundTransparency = 1})
            task.wait(0.2)
            oldPage.Visible = false
            oldPage.Position = UDim2.new(0, 20, 0, 0) -- Reset vị trí
        end
        
        -- Đổi màu nút
        for _, child in pairs(self.Sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                Tween(child, 0.1, {BackgroundColor3 = Theme.Background, TextColor3 = Theme.TextDim})
            end
        end
        Tween(tabBtn, 0.1, {BackgroundColor3 = Theme.Element, TextColor3 = Theme.Accent})

        -- Hiện tab mới (Trượt từ phải vào)
        self._currentTab = tabPage
        tabPage.Position = UDim2.new(0, 20, 0, 0)
        tabPage.BackgroundTransparency = 1
        tabPage.Visible = true
        Tween(tabPage, 0.3, {Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1})
    end)

    -- Tự động mở tab đầu tiên
    if not self._currentTab then
        self._currentTab = tabPage
        tabPage.Visible = true
        tabPage.Position = UDim2.new(0, 0, 0, 0)
        Tween(tabBtn, 0.1, {BackgroundColor3 = Theme.Element, TextColor3 = Theme.Accent})
    end

    return tabPage -- Trả về page để add element
end

-- ==========================================
-- CÁC COMPONENTS (THÀNH PHẦN)
-- ==========================================

-- 1. BUTTON
function Library:AddButton(parent, title, callback)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Theme.Element,
        Text = title,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        Parent = parent
    }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })

    btn.MouseEnter:Connect(function() Tween(btn, 0.1, {BackgroundColor3 = Theme.ElementHover}) end)
    btn.MouseLeave:Connect(function() Tween(btn, 0.1, {BackgroundColor3 = Theme.Element}) end)
    btn.MouseButton1Click:Connect(function() if callback then callback() end end)
    return btn
end

-- 2. TOGGLE
function Library:AddToggle(parent, title, default, callback)
    local isOn = default or false
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Element, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })
    
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    
    local bg = Create("Frame", { Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -55, 0.5, -10), BackgroundColor3 = isOn and Theme.Accent or Theme.Sidebar, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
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
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 55), BackgroundColor3 = Theme.Element, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })
    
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

-- 4. COLOR PICKER (Phức tạp nhất)
function Library:AddColorPicker(parent, title, defaultColor, callback)
    local currentColor = defaultColor or Color3.fromRGB(255, 255, 255)
    local isOpen = false
    
    -- Khung chứa chính
    local frame = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.Element, ClipsDescendants = true, Parent = parent }, { Create("UICorner", { CornerRadius = UDim.new(0, 8) }) })
    Create("TextLabel", { Text = title, Size = UDim2.new(0.7, 0, 0, 40), Position = UDim2.new(0, 15, 0, 0), BackgroundTransparency = 1, TextColor3 = Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = frame })
    
    -- Nút hiển thị màu
    local colorDisplay = Create("Frame", { Size = UDim2.new(0, 60, 0, 24), Position = UDim2.new(1, -75, 0.5, -12), BackgroundColor3 = currentColor, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 4) }) })
    
    -- Nút bấm mở rộng
    local btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", Parent = frame })

    -- Bảng chọn màu (Mở rộng ra bên dưới)
    local pickerArea = Create("Frame", { Size = UDim2.new(1, -20, 0, 160), Position = UDim2.new(0, 10, 0, 45), BackgroundColor3 = Theme.Sidebar, Parent = frame }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    
    -- Bảng màu (Hue)
    local colorMap = Create("Frame", { Size = UDim2.new(1, 0, 0, 100), Position = UDim2.new(0, 0, 0, 0), Parent = pickerArea }, { Create("UICorner", { CornerRadius = UDim.new(0, 6) }) })
    local mapGradient = Create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255,0,0), Color3.fromRGB(255,255,0), Color3.fromRGB(0,255,0), Color3.fromRGB(0,255,255), Color3.fromRGB(0,0,255), Color3.fromRGB(255,0,255), Color3.fromRGB(255,0,0)), Parent = colorMap })
    local whiteGradient = Create("UIGradient", { Color = ColorSequence.new(Color3.new(1,1,1)), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}), Rotation = 90, Parent = colorMap })

    -- Cần 2 lớp Gradient để tạo bảng màu hoàn chỉnh, nhưng trong Roblox UI cơ bản hơi khó, 
    -- Nên tôi sẽ làm thanh kéo Hue (Đơn giản và hiệu quả hơn trong Roblox)
    
    -- Xóa bảng màu phức tạp, chuyển sang Thanh Hue Slider (Dễ code hơn)
    colorMap.Visible = false
    
    local hueBar = Create("Frame", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, 10), Parent = pickerArea }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
    Create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255,0,0), Color3.fromRGB(255,255,0), Color3.fromRGB(0,255,0), Color3.fromRGB(0,255,255), Color3.fromRGB(0,0,255), Color3.fromRGB(255,0,255), Color3.fromRGB(255,0,0)), Parent = hueBar })
    
    local hueKnob = Create("Frame", { Size = UDim2.new(0, 10, 1.5, 0), Position = UDim2.new(0, 0, -0.25, 0), BackgroundColor3 = Color3.new(1,1,1), Parent = hueBar }, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }), Create("UIStroke", { Color = Color3.new(0,0,0) }) })

    -- Logic kéo Hue Slider
    local hueDragging = false
    hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hueDragging = true end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if hueDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local percent = math.clamp((UserInputService:GetMouseLocation().X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
            hueKnob.Position = UDim2.new(percent, -5, -0.25, 0)
            currentColor = Color3.fromHSV(percent, 1, 1) -- Lấy màu theo Hue
            colorDisplay.BackgroundColor3 = currentColor
            if callback then callback(currentColor) end
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then hueDragging = false end
    end)

    -- Nút mở/đóng bảng màu
    btn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and UDim2.new(1, 0, 0, 210) or UDim2.new(1, 0, 0, 40)
        Tween(frame, 0.3, {Size = targetSize})
    end)
    
    return btn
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
