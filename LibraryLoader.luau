local lib = {RainbowColorValue = 0, HueSelectionPosition = 0}

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local PresetColor = Color3.fromRGB(44, 120, 224)
local CloseBind = Enum.KeyCode.RightControl

local OUT = Enum.EasingDirection.Out
local QUART = Enum.EasingStyle.Quart

local ROW_COLOR = Color3.fromRGB(34, 34, 34)
local HOVER_COLOR = Color3.fromRGB(37, 37, 37)
local TRACK_COLOR = Color3.fromRGB(50, 50, 50)
local WHITE = Color3.fromRGB(255, 255, 255)
local DIM_TEXT = Color3.fromRGB(150, 150, 150)

--// Helpers

local function Tween(object, duration, properties)
    local tween = TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quad, OUT), properties)
    tween:Play()
    return tween
end

local function IsClick(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function AddHover(button)
    button.MouseEnter:Connect(function()
        Tween(button, .3, {BackgroundColor3 = HOVER_COLOR})
    end)
    button.MouseLeave:Connect(function()
        Tween(button, .2, {BackgroundColor3 = ROW_COLOR})
    end)
end

-- Every object that uses the accent colour registers here once, instead of
-- each one running its own `while wait()` loop forever.
local AccentObjects = {}

local function Accent(object, property)
    table.insert(AccentObjects, {object, property})
    object[property] = PresetColor
end

local function ApplyAccent()
    for _, entry in ipairs(AccentObjects) do
        entry[1][entry[2]] = PresetColor
    end
end

-- CoreGui is only writable from plugins / elevated contexts. In a normal
-- LocalScript parenting there throws, so fall back to PlayerGui.
local function GetGuiParent()
    local ok, coreGui = pcall(function()
        local cg = game:GetService("CoreGui")
        local probe = Instance.new("Folder")
        probe.Parent = cg
        probe:Destroy()
        return cg
    end)
    if ok and coreGui then
        return coreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local ui = Instance.new("ScreenGui")
ui.Name = "ui"
ui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ui.ResetOnSpawn = false
ui.Parent = GetGuiParent()

-- Shared rainbow value, time-based so it runs at the same speed at any FPS.
local RAINBOW_CYCLE_SECONDS = 8.5
RunService.Heartbeat:Connect(function(dt)
    lib.RainbowColorValue = (lib.RainbowColorValue + dt / RAINBOW_CYCLE_SECONDS) % 1
    lib.HueSelectionPosition = (1 - lib.RainbowColorValue) * 80
end)

local function MakeDraggable(topbarobject, object)
    local Dragging = false
    local DragInput = nil
    local DragStart = nil
    local StartPosition = nil

    local function Update(input)
        local Delta = input.Position - DragStart
        object.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + Delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + Delta.Y
        )
    end

    topbarobject.InputBegan:Connect(function(input)
        if IsClick(input) then
            Dragging = true
            DragStart = input.Position
            StartPosition = object.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    Dragging = false
                end
            end)
        end
    end)

    topbarobject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            DragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == DragInput and Dragging then
            Update(input)
        end
    end)
end

function lib:ChangePresetColor(toch)
    PresetColor = toch
    ApplyAccent()
end

function lib:Window(text, preset, closebind)
    CloseBind = closebind or Enum.KeyCode.RightControl
    PresetColor = preset or Color3.fromRGB(44, 120, 224)
    ApplyAccent()

    local firstTab = true -- was the global `fs`, which leaked between windows

    local Main = Instance.new("Frame")
    local TabHold = Instance.new("Frame")
    local TabHoldLayout = Instance.new("UIListLayout")
    local Title = Instance.new("TextLabel")
    local TabFolder = Instance.new("Folder")
    local DragFrame = Instance.new("Frame")

    Main.Name = "Main"
    Main.Parent = ui
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Main.BorderSizePixel = 0
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Main.Size = UDim2.new(0, 0, 0, 0)
    Main.ClipsDescendants = true
    Main.Visible = true

    TabHold.Name = "TabHold"
    TabHold.Parent = Main
    TabHold.BackgroundTransparency = 1
    TabHold.Position = UDim2.new(0.0339285731, 0, 0.147335425, 0)
    TabHold.Size = UDim2.new(0, 107, 0, 254)

    TabHoldLayout.Name = "TabHoldLayout"
    TabHoldLayout.Parent = TabHold
    TabHoldLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabHoldLayout.Padding = UDim.new(0, 11)

    Title.Name = "Title"
    Title.Parent = Main
    Title.BackgroundTransparency = 1
    Title.Position = UDim2.new(0.0339285731, 0, 0.0564263314, 0)
    Title.Size = UDim2.new(0, 200, 0, 23)
    Title.Font = Enum.Font.GothamSemibold
    Title.Text = text or ""
    Title.TextColor3 = Color3.fromRGB(68, 68, 68)
    Title.TextSize = 12
    Title.TextXAlignment = Enum.TextXAlignment.Left

    DragFrame.Name = "DragFrame"
    DragFrame.Parent = Main
    DragFrame.BackgroundTransparency = 1
    DragFrame.Size = UDim2.new(0, 560, 0, 41)

    TabFolder.Name = "TabFolder"
    TabFolder.Parent = Main

    Main:TweenSize(UDim2.new(0, 560, 0, 319), OUT, QUART, .6, true)

    MakeDraggable(DragFrame, Main)

    local uitoggled = false
    UserInputService.InputBegan:Connect(function(io, gameProcessed)
        if gameProcessed or io.KeyCode ~= CloseBind then
            return
        end
        uitoggled = not uitoggled
        if uitoggled then
            Main:TweenSize(UDim2.new(0, 0, 0, 0), OUT, QUART, .6, true)
            task.delay(.5, function()
                -- only hide if the user didn't reopen during the animation
                if uitoggled then
                    ui.Enabled = false
                end
            end)
        else
            ui.Enabled = true -- was `knixhub.Enabled`, an undefined global
            Main:TweenSize(UDim2.new(0, 560, 0, 319), OUT, QUART, .6, true)
        end
    end)

    function lib:Notification(texttitle, textdesc, textbtn)
        local NotificationHold = Instance.new("TextButton")
        local NotificationFrame = Instance.new("Frame")
        local OkayBtn = Instance.new("TextButton")
        local OkayBtnCorner = Instance.new("UICorner")
        local OkayBtnTitle = Instance.new("TextLabel")
        local NotificationTitle = Instance.new("TextLabel")
        local NotificationDesc = Instance.new("TextLabel")

        NotificationHold.Name = "NotificationHold"
        NotificationHold.Parent = Main
        NotificationHold.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        NotificationHold.BackgroundTransparency = 1
        NotificationHold.BorderSizePixel = 0
        NotificationHold.Size = UDim2.new(1, 0, 1, 0)
        NotificationHold.ZIndex = 10
        NotificationHold.AutoButtonColor = false
        NotificationHold.Text = ""

        NotificationFrame.Name = "NotificationFrame"
        NotificationFrame.Parent = NotificationHold
        NotificationFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        NotificationFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        NotificationFrame.BorderSizePixel = 0
        NotificationFrame.ClipsDescendants = true
        NotificationFrame.Position = UDim2.new(0.5, 0, 0.498432577, 0)
        NotificationFrame.Size = UDim2.new(0, 0, 0, 0)
        NotificationFrame.ZIndex = 11

        OkayBtn.Name = "OkayBtn"
        OkayBtn.Parent = NotificationFrame
        OkayBtn.BackgroundColor3 = ROW_COLOR
        OkayBtn.BorderSizePixel = 0
        OkayBtn.Position = UDim2.new(0.0609756112, 0, 0.720207274, 0)
        OkayBtn.Size = UDim2.new(0, 144, 0, 42)
        OkayBtn.ZIndex = 12
        OkayBtn.AutoButtonColor = false
        OkayBtn.Text = ""

        OkayBtnCorner.CornerRadius = UDim.new(0, 5)
        OkayBtnCorner.Name = "OkayBtnCorner"
        OkayBtnCorner.Parent = OkayBtn

        OkayBtnTitle.Name = "OkayBtnTitle"
        OkayBtnTitle.Parent = OkayBtn
        OkayBtnTitle.BackgroundTransparency = 1
        OkayBtnTitle.Position = UDim2.new(0.0763888881, 0, 0, 0)
        OkayBtnTitle.Size = UDim2.new(0, 122, 0, 42)
        OkayBtnTitle.ZIndex = 13
        OkayBtnTitle.Font = Enum.Font.Gotham
        OkayBtnTitle.Text = textbtn or "Okay"
        OkayBtnTitle.TextColor3 = WHITE
        OkayBtnTitle.TextSize = 14
        OkayBtnTitle.TextXAlignment = Enum.TextXAlignment.Left

        NotificationTitle.Name = "NotificationTitle"
        NotificationTitle.Parent = NotificationFrame
        NotificationTitle.BackgroundTransparency = 1
        NotificationTitle.Position = UDim2.new(0.0670731738, 0, 0.0829015523, 0)
        NotificationTitle.Size = UDim2.new(0, 143, 0, 26)
        NotificationTitle.ZIndex = 12
        NotificationTitle.Font = Enum.Font.Gotham
        NotificationTitle.Text = texttitle or ""
        NotificationTitle.TextColor3 = WHITE
        NotificationTitle.TextSize = 18
        NotificationTitle.TextXAlignment = Enum.TextXAlignment.Left

        NotificationDesc.Name = "NotificationDesc"
        NotificationDesc.Parent = NotificationFrame
        NotificationDesc.BackgroundTransparency = 1
        NotificationDesc.Position = UDim2.new(0.0670000017, 0, 0.218999997, 0)
        NotificationDesc.Size = UDim2.new(0, 143, 0, 91)
        NotificationDesc.ZIndex = 12
        NotificationDesc.Font = Enum.Font.Gotham
        NotificationDesc.Text = textdesc or ""
        NotificationDesc.TextColor3 = WHITE
        NotificationDesc.TextSize = 15
        NotificationDesc.TextWrapped = true
        NotificationDesc.TextXAlignment = Enum.TextXAlignment.Left
        NotificationDesc.TextYAlignment = Enum.TextYAlignment.Top

        AddHover(OkayBtn)

        -- Animate in a separate thread so calling Notification() doesn't
        -- freeze the caller's script for 0.4s.
        task.spawn(function()
            Tween(NotificationHold, .3, {BackgroundTransparency = 0.7})
            task.wait(0.4)
            NotificationFrame:TweenSize(UDim2.new(0, 164, 0, 193), OUT, QUART, .6, true)
        end)

        local closing = false
        OkayBtn.MouseButton1Click:Connect(function()
            if closing then
                return
            end
            closing = true
            NotificationFrame:TweenSize(UDim2.new(0, 0, 0, 0), OUT, QUART, .6, true)
            task.wait(0.4)
            Tween(NotificationHold, .3, {BackgroundTransparency = 1})
            task.wait(.3)
            NotificationHold:Destroy()
        end)
    end

    local tabhold = {}
    function tabhold:Tab(text)
        local TabBtn = Instance.new("TextButton")
        local TabTitle = Instance.new("TextLabel")
        local TabBtnIndicator = Instance.new("Frame")
        local TabBtnIndicatorCorner = Instance.new("UICorner")

        TabBtn.Name = "TabBtn"
        TabBtn.Parent = TabHold
        TabBtn.BackgroundTransparency = 1
        TabBtn.Size = UDim2.new(0, 107, 0, 21)
        TabBtn.Text = ""

        TabTitle.Name = "TabTitle"
        TabTitle.Parent = TabBtn
        TabTitle.BackgroundTransparency = 1
        TabTitle.Size = UDim2.new(0, 107, 0, 21)
        TabTitle.Font = Enum.Font.Gotham
        TabTitle.Text = text or ""
        TabTitle.TextColor3 = DIM_TEXT
        TabTitle.TextSize = 14
        TabTitle.TextXAlignment = Enum.TextXAlignment.Left

        TabBtnIndicator.Name = "TabBtnIndicator"
        TabBtnIndicator.Parent = TabBtn
        TabBtnIndicator.BorderSizePixel = 0
        TabBtnIndicator.Position = UDim2.new(0, 0, 1, 0)
        TabBtnIndicator.Size = UDim2.new(0, 0, 0, 2)
        Accent(TabBtnIndicator, "BackgroundColor3")

        TabBtnIndicatorCorner.Name = "TabBtnIndicatorCorner"
        TabBtnIndicatorCorner.Parent = TabBtnIndicator

        local Tab = Instance.new("ScrollingFrame")
        local TabLayout = Instance.new("UIListLayout")

        Tab.Name = "Tab"
        Tab.Parent = TabFolder
        Tab.Active = true
        Tab.BackgroundTransparency = 1
        Tab.BorderSizePixel = 0
        Tab.Position = UDim2.new(0.31400001, 0, 0.147, 0)
        Tab.Size = UDim2.new(0, 373, 0, 254)
        Tab.CanvasSize = UDim2.new(0, 0, 0, 0)
        Tab.ScrollBarThickness = 3
        Tab.Visible = false

        TabLayout.Name = "TabLayout"
        TabLayout.Parent = Tab
        TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
        TabLayout.Padding = UDim.new(0, 6)

        -- Keep the canvas in sync automatically (also while dropdowns /
        -- colour pickers are animating open or closed).
        local function UpdateCanvas()
            Tab.CanvasSize = UDim2.new(0, 0, 0, TabLayout.AbsoluteContentSize.Y)
        end
        TabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateCanvas)

        if firstTab then
            firstTab = false
            TabBtnIndicator.Size = UDim2.new(0, 13, 0, 2)
            TabTitle.TextColor3 = WHITE
            Tab.Visible = true
        end

        TabBtn.MouseButton1Click:Connect(function()
            for _, v in ipairs(TabFolder:GetChildren()) do
                if v.Name == "Tab" then
                    v.Visible = false
                end
            end
            Tab.Visible = true

            for _, v in ipairs(TabHold:GetChildren()) do
                if v.Name == "TabBtn" and v ~= TabBtn then
                    v.TabBtnIndicator:TweenSize(UDim2.new(0, 0, 0, 2), OUT, QUART, .2, true)
                    Tween(v.TabTitle, .3, {TextColor3 = DIM_TEXT})
                end
            end
            TabBtnIndicator:TweenSize(UDim2.new(0, 13, 0, 2), OUT, QUART, .2, true)
            Tween(TabTitle, .3, {TextColor3 = WHITE})
        end)

        local tabcontent = {}

        function tabcontent:Button(text, callback)
            local Button = Instance.new("TextButton")
            local ButtonCorner = Instance.new("UICorner")
            local ButtonTitle = Instance.new("TextLabel")

            Button.Name = "Button"
            Button.Parent = Tab
            Button.BackgroundColor3 = ROW_COLOR
            Button.BorderSizePixel = 0
            Button.Size = UDim2.new(0, 363, 0, 42)
            Button.AutoButtonColor = false
            Button.Text = ""

            ButtonCorner.CornerRadius = UDim.new(0, 5)
            ButtonCorner.Name = "ButtonCorner"
            ButtonCorner.Parent = Button

            ButtonTitle.Name = "ButtonTitle"
            ButtonTitle.Parent = Button
            ButtonTitle.BackgroundTransparency = 1
            ButtonTitle.Position = UDim2.new(0.0358126722, 0, 0, 0)
            ButtonTitle.Size = UDim2.new(0, 187, 0, 42)
            ButtonTitle.Font = Enum.Font.Gotham
            ButtonTitle.Text = text or ""
            ButtonTitle.TextColor3 = WHITE
            ButtonTitle.TextSize = 14
            ButtonTitle.TextXAlignment = Enum.TextXAlignment.Left

            AddHover(Button)

            Button.MouseButton1Click:Connect(function()
                pcall(callback)
            end)
        end

        function tabcontent:Toggle(text, default, callback)
            local toggled = false

            local Toggle = Instance.new("TextButton")
            local ToggleCorner = Instance.new("UICorner")
            local ToggleTitle = Instance.new("TextLabel")
            local FrameToggle1 = Instance.new("Frame")
            local FrameToggle1Corner = Instance.new("UICorner")
            local FrameToggle2 = Instance.new("Frame")
            local FrameToggle2Corner = Instance.new("UICorner")
            local FrameToggle3 = Instance.new("Frame")
            local FrameToggle3Corner = Instance.new("UICorner")
            local FrameToggleCircle = Instance.new("Frame")
            local FrameToggleCircleCorner = Instance.new("UICorner")

            Toggle.Name = "Toggle"
            Toggle.Parent = Tab
            Toggle.BackgroundColor3 = ROW_COLOR
            Toggle.BorderSizePixel = 0
            Toggle.Size = UDim2.new(0, 363, 0, 42)
            Toggle.AutoButtonColor = false
            Toggle.Text = ""

            ToggleCorner.CornerRadius = UDim.new(0, 5)
            ToggleCorner.Name = "ToggleCorner"
            ToggleCorner.Parent = Toggle

            ToggleTitle.Name = "ToggleTitle"
            ToggleTitle.Parent = Toggle
            ToggleTitle.BackgroundTransparency = 1
            ToggleTitle.Position = UDim2.new(0.0358126722, 0, 0, 0)
            ToggleTitle.Size = UDim2.new(0, 187, 0, 42)
            ToggleTitle.Font = Enum.Font.Gotham
            ToggleTitle.Text = text or ""
            ToggleTitle.TextColor3 = WHITE
            ToggleTitle.TextSize = 14
            ToggleTitle.TextXAlignment = Enum.TextXAlignment.Left

            FrameToggle1.Name = "FrameToggle1"
            FrameToggle1.Parent = Toggle
            FrameToggle1.BackgroundColor3 = TRACK_COLOR
            FrameToggle1.BorderSizePixel = 0
            FrameToggle1.Position = UDim2.new(0.859504104, 0, 0.285714298, 0)
            FrameToggle1.Size = UDim2.new(0, 37, 0, 18)

            FrameToggle1Corner.Name = "FrameToggle1Corner"
            FrameToggle1Corner.Parent = FrameToggle1

            FrameToggle2.Name = "FrameToggle2"
            FrameToggle2.Parent = FrameToggle1
            FrameToggle2.BackgroundColor3 = ROW_COLOR
            FrameToggle2.BorderSizePixel = 0
            FrameToggle2.Position = UDim2.new(0.0489999987, 0, 0.0930000022, 0)
            FrameToggle2.Size = UDim2.new(0, 33, 0, 14)

            FrameToggle2Corner.Name = "FrameToggle2Corner"
            FrameToggle2Corner.Parent = FrameToggle2

            FrameToggle3.Name = "FrameToggle3"
            FrameToggle3.Parent = FrameToggle1
            FrameToggle3.BackgroundTransparency = 1
            FrameToggle3.BorderSizePixel = 0
            FrameToggle3.Size = UDim2.new(0, 37, 0, 18)
            Accent(FrameToggle3, "BackgroundColor3")

            FrameToggle3Corner.Name = "FrameToggle3Corner"
            FrameToggle3Corner.Parent = FrameToggle3

            FrameToggleCircle.Name = "FrameToggleCircle"
            FrameToggleCircle.Parent = FrameToggle1
            FrameToggleCircle.BackgroundColor3 = TRACK_COLOR
            FrameToggleCircle.BorderSizePixel = 0
            FrameToggleCircle.Position = UDim2.new(0.127000004, 0, 0.222000003, 0)
            FrameToggleCircle.Size = UDim2.new(0, 10, 0, 10)

            FrameToggleCircleCorner.Name = "FrameToggleCircleCorner"
            FrameToggleCircleCorner.Parent = FrameToggleCircle

            local function SetState(state)
                toggled = state
                if state then
                    Tween(Toggle, .3, {BackgroundColor3 = HOVER_COLOR})
                    Tween(FrameToggle1, .3, {BackgroundTransparency = 1})
                    Tween(FrameToggle2, .3, {BackgroundTransparency = 1})
                    Tween(FrameToggle3, .3, {BackgroundTransparency = 0})
                    Tween(FrameToggleCircle, .3, {BackgroundColor3 = WHITE})
                    FrameToggleCircle:TweenPosition(UDim2.new(0.587, 0, 0.222000003, 0), OUT, QUART, .2, true)
                else
                    Tween(Toggle, .3, {BackgroundColor3 = ROW_COLOR})
                    Tween(FrameToggle1, .3, {BackgroundTransparency = 0})
                    Tween(FrameToggle2, .3, {BackgroundTransparency = 0})
                    Tween(FrameToggle3, .3, {BackgroundTransparency = 1})
                    Tween(FrameToggleCircle, .3, {BackgroundColor3 = TRACK_COLOR})
                    FrameToggleCircle:TweenPosition(UDim2.new(0.127000004, 0, 0.222000003, 0), OUT, QUART, .2, true)
                end
                pcall(callback, toggled)
            end

            Toggle.MouseButton1Click:Connect(function()
                SetState(not toggled)
            end)

            if default == true then
                SetState(true) -- now also fires the callback so your script's state matches the UI
            end
        end

        function tabcontent:Slider(text, min, max, start, callback)
            min = min or 0
            max = max or 100
            if max < min then
                min, max = max, min
            end
            local range = max - min
            if range == 0 then
                range = 1
            end
            start = math.clamp(start or min, min, max)
            local startScale = (start - min) / range

            local dragging = false
            local lastValue = nil

            local Slider = Instance.new("TextButton")
            local SliderCorner = Instance.new("UICorner")
            local SliderTitle = Instance.new("TextLabel")
            local SliderValue = Instance.new("TextLabel")
            local SlideFrame = Instance.new("Frame")
            local CurrentValueFrame = Instance.new("Frame")
            local SlideCircle = Instance.new("ImageButton")
            local SlideHitbox = Instance.new("Frame")

            Slider.Name = "Slider"
            Slider.Parent = Tab
            Slider.BackgroundColor3 = ROW_COLOR
            Slider.BorderSizePixel = 0
            Slider.Size = UDim2.new(0, 363, 0, 60)
            Slider.AutoButtonColor = false
            Slider.Text = ""

            SliderCorner.CornerRadius = UDim.new(0, 5)
            SliderCorner.Name = "SliderCorner"
            SliderCorner.Parent = Slider

            SliderTitle.Name = "SliderTitle"
            SliderTitle.Parent = Slider
            SliderTitle.BackgroundTransparency = 1
            SliderTitle.Position = UDim2.new(0.0358126722, 0, 0, 0)
            SliderTitle.Size = UDim2.new(0, 187, 0, 42)
            SliderTitle.Font = Enum.Font.Gotham
            SliderTitle.Text = text or ""
            SliderTitle.TextColor3 = WHITE
            SliderTitle.TextSize = 14
            SliderTitle.TextXAlignment = Enum.TextXAlignment.Left

            SliderValue.Name = "SliderValue"
            SliderValue.Parent = Slider
            SliderValue.BackgroundTransparency = 1
            SliderValue.Position = UDim2.new(0.0358126722, 0, 0, 0)
            SliderValue.Size = UDim2.new(0, 335, 0, 42)
            SliderValue.Font = Enum.Font.Gotham
            SliderValue.Text = tostring(math.floor(start))
            SliderValue.TextColor3 = WHITE
            SliderValue.TextSize = 14
            SliderValue.TextXAlignment = Enum.TextXAlignment.Right

            SlideFrame.Name = "SlideFrame"
            SlideFrame.Parent = Slider
            SlideFrame.BackgroundColor3 = TRACK_COLOR
            SlideFrame.BorderSizePixel = 0
            SlideFrame.Position = UDim2.new(0.0342647657, 0, 0.686091602, 0)
            SlideFrame.Size = UDim2.new(0, 335, 0, 3)

            CurrentValueFrame.Name = "CurrentValueFrame"
            CurrentValueFrame.Parent = SlideFrame
            CurrentValueFrame.BorderSizePixel = 0
            CurrentValueFrame.Size = UDim2.new(startScale, 0, 0, 3)
            Accent(CurrentValueFrame, "BackgroundColor3")

            SlideCircle.Name = "SlideCircle"
            SlideCircle.Parent = SlideFrame
            SlideCircle.BackgroundTransparency = 1
            SlideCircle.Position = UDim2.new(startScale, -6, -1.30499995, 0)
            SlideCircle.Size = UDim2.new(0, 11, 0, 11)
            SlideCircle.Image = "rbxassetid://3570695787"
            Accent(SlideCircle, "ImageColor3")

            -- Invisible, taller grab area so you don't have to hit the 3px bar
            -- or the 11px circle exactly.
            SlideHitbox.Name = "SlideHitbox"
            SlideHitbox.Parent = Slider
            SlideHitbox.BackgroundTransparency = 1
            SlideHitbox.Position = UDim2.new(0.0342647657, 0, 0, 32)
            SlideHitbox.Size = UDim2.new(0, 335, 0, 20)

            local function move(x)
                local scale = math.clamp((x - SlideFrame.AbsolutePosition.X) / SlideFrame.AbsoluteSize.X, 0, 1)
                CurrentValueFrame:TweenSize(UDim2.new(scale, 0, 0, 3), OUT, Enum.EasingStyle.Sine, 0.1, true)
                SlideCircle:TweenPosition(UDim2.new(scale, -6, -1.30499995, 0), OUT, Enum.EasingStyle.Sine, 0.1, true)
                local value = math.floor(scale * (max - min) + min)
                if value ~= lastValue then
                    lastValue = value
                    SliderValue.Text = tostring(value)
                    pcall(callback, value)
                end
            end

            local function beginDrag(input)
                if IsClick(input) then
                    dragging = true
                    move(input.Position.X)
                end
            end
            SlideCircle.InputBegan:Connect(beginDrag)
            SlideHitbox.InputBegan:Connect(beginDrag)

            -- Listen globally so releasing the mouse anywhere stops the drag
            -- (before, releasing off the circle left the slider stuck to the mouse).
            UserInputService.InputEnded:Connect(function(input)
                if IsClick(input) then
                    dragging = false
                end
            end)

            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    move(input.Position.X)
                end
            end)
        end

        function tabcontent:Dropdown(text, list, callback)
            local droptog = false
            local framesize = 0
            local itemcount = 0
            list = list or {}

            local Dropdown = Instance.new("Frame")
            local DropdownCorner = Instance.new("UICorner")
            local DropdownBtn = Instance.new("TextButton")
            local DropdownTitle = Instance.new("TextLabel")
            local ArrowImg = Instance.new("ImageLabel")
            local DropItemHolder = Instance.new("ScrollingFrame")
            local DropLayout = Instance.new("UIListLayout")

            Dropdown.Name = "Dropdown"
            Dropdown.Parent = Tab
            Dropdown.BackgroundColor3 = ROW_COLOR
            Dropdown.BorderSizePixel = 0
            Dropdown.ClipsDescendants = true
            Dropdown.Size = UDim2.new(0, 363, 0, 42)

            DropdownCorner.CornerRadius = UDim.new(0, 5)
            DropdownCorner.Name = "DropdownCorner"
            DropdownCorner.Parent = Dropdown

            DropdownBtn.Name = "DropdownBtn"
            DropdownBtn.Parent = Dropdown
            DropdownBtn.BackgroundTransparency = 1
            DropdownBtn.Size = UDim2.new(0, 363, 0, 42)
            DropdownBtn.Text = ""

            DropdownTitle.Name = "DropdownTitle"
            DropdownTitle.Parent = Dropdown
            DropdownTitle.BackgroundTransparency = 1
            DropdownTitle.Position = UDim2.new(0.0358126722, 0, 0, 0)
            DropdownTitle.Size = UDim2.new(0, 187, 0, 42)
            DropdownTitle.Font = Enum.Font.Gotham
            DropdownTitle.Text = text or ""
            DropdownTitle.TextColor3 = WHITE
            DropdownTitle.TextSize = 14
            DropdownTitle.TextXAlignment = Enum.TextXAlignment.Left

            ArrowImg.Name = "ArrowImg"
            ArrowImg.Parent = DropdownTitle
            ArrowImg.BackgroundTransparency = 1
            ArrowImg.Position = UDim2.new(1.65240645, 0, 0.190476194, 0)
            ArrowImg.Size = UDim2.new(0, 26, 0, 26)
            ArrowImg.Image = "rbxassetid://6034818375"

            DropItemHolder.Name = "DropItemHolder"
            DropItemHolder.Parent = DropdownTitle
            DropItemHolder.Active = true
            DropItemHolder.BackgroundTransparency = 1
            DropItemHolder.BorderSizePixel = 0
            DropItemHolder.Position = UDim2.new(-0.00400000019, 0, 1.04999995, 0)
            DropItemHolder.Size = UDim2.new(0, 342, 0, 0)
            DropItemHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
            DropItemHolder.ScrollBarThickness = 3

            DropLayout.Name = "DropLayout"
            DropLayout.Parent = DropItemHolder
            DropLayout.SortOrder = Enum.SortOrder.LayoutOrder
            DropLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                DropItemHolder.CanvasSize = UDim2.new(0, 0, 0, DropLayout.AbsoluteContentSize.Y)
            end)

            local function SetOpen(open)
                droptog = open
                if open then
                    Dropdown:TweenSize(UDim2.new(0, 363, 0, 55 + framesize), OUT, QUART, .2, true)
                    Tween(ArrowImg, .3, {Rotation = 270})
                else
                    Dropdown:TweenSize(UDim2.new(0, 363, 0, 42), OUT, QUART, .2, true)
                    Tween(ArrowImg, .3, {Rotation = 0})
                end
            end

            DropdownBtn.MouseButton1Click:Connect(function()
                SetOpen(not droptog)
            end)

            for _, v in ipairs(list) do
                itemcount = itemcount + 1
                if itemcount <= 3 then
                    framesize = framesize + 26
                    DropItemHolder.Size = UDim2.new(0, 342, 0, framesize)
                end

                local Item = Instance.new("TextButton")
                local ItemCorner = Instance.new("UICorner")

                Item.Name = "Item"
                Item.Parent = DropItemHolder
                Item.BackgroundColor3 = ROW_COLOR
                Item.BorderSizePixel = 0
                Item.ClipsDescendants = true
                Item.Size = UDim2.new(0, 335, 0, 25)
                Item.AutoButtonColor = false
                Item.Font = Enum.Font.Gotham
                Item.Text = tostring(v)
                Item.TextColor3 = WHITE
                Item.TextSize = 15

                ItemCorner.CornerRadius = UDim.new(0, 4)
                ItemCorner.Name = "ItemCorner"
                ItemCorner.Parent = Item

                Item.MouseEnter:Connect(function()
                    Tween(Item, .3, {BackgroundColor3 = HOVER_COLOR})
                end)
                Item.MouseLeave:Connect(function()
                    Tween(Item, .3, {BackgroundColor3 = ROW_COLOR})
                end)

                Item.MouseButton1Click:Connect(function()
                    DropdownTitle.Text = (text or "") .. " - " .. tostring(v)
                    pcall(callback, v)
                    SetOpen(false)
                end)
            end
        end

        function tabcontent:Colorpicker(text, preset, callback)
            preset = preset or Color3.fromRGB(255, 0, 4)

            local ColorPickerToggled = false
            local OldToggleColor = preset
            local OldColor = preset
            local OldColorSelectionPosition = nil
            local OldHueSelectionPosition = nil
            local ColorH, ColorS, ColorV = Color3.toHSV(preset)
            local RainbowColorPicker = false
            local RainbowThread = nil
            local ColorInput = nil
            local HueInput = nil

            local Colorpicker = Instance.new("Frame")
            local ColorpickerCorner = Instance.new("UICorner")
            local ColorpickerTitle = Instance.new("TextLabel")
            local BoxColor = Instance.new("Frame")
            local BoxColorCorner = Instance.new("UICorner")
            local ConfirmBtn = Instance.new("TextButton")
            local ConfirmBtnCorner = Instance.new("UICorner")
            local ConfirmBtnTitle = Instance.new("TextLabel")
            local ColorpickerBtn = Instance.new("TextButton")
            local RainbowToggle = Instance.new("TextButton")
            local RainbowToggleCorner = Instance.new("UICorner")
            local RainbowToggleTitle = Instance.new("TextLabel")
            local FrameRainbowToggle1 = Instance.new("Frame")
            local FrameRainbowToggle1Corner = Instance.new("UICorner")
            local FrameRainbowToggle2 = Instance.new("Frame")
            local FrameRainbowToggle2Corner = Instance.new("UICorner")
            local FrameRainbowToggle3 = Instance.new("Frame")
            local FrameRainbowToggle3Corner = Instance.new("UICorner")
            local FrameRainbowToggleCircle = Instance.new("Frame")
            local FrameRainbowToggleCircleCorner = Instance.new("UICorner")
            local Color = Instance.new("ImageLabel")
            local ColorCorner = Instance.new("UICorner")
            local ColorSelection = Instance.new("ImageLabel")
            local Hue = Instance.new("ImageLabel")
            local HueCorner = Instance.new("UICorner")
            local HueGradient = Instance.new("UIGradient")
            local HueSelection = Instance.new("ImageLabel")

            Colorpicker.Name = "Colorpicker"
            Colorpicker.Parent = Tab
            Colorpicker.BackgroundColor3 = ROW_COLOR
            Colorpicker.BorderSizePixel = 0
            Colorpicker.ClipsDescendants = true
            Colorpicker.Size = UDim2.new(0, 363, 0, 42)

            ColorpickerCorner.CornerRadius = UDim.new(0, 5)
            ColorpickerCorner.Name = "ColorpickerCorner"
            ColorpickerCorner.Parent = Colorpicker

            ColorpickerTitle.Name = "ColorpickerTitle"
            ColorpickerTitle.Parent = Colorpicker
            ColorpickerTitle.BackgroundTransparency = 1
            ColorpickerTitle.Position = UDim2.new(0.0358126722, 0, 0, 0)
            ColorpickerTitle.Size = UDim2.new(0, 187, 0, 42)
            ColorpickerTitle.Font = Enum.Font.Gotham
            ColorpickerTitle.Text = text or ""
            ColorpickerTitle.TextColor3 = WHITE
            ColorpickerTitle.TextSize = 14
            ColorpickerTitle.TextXAlignment = Enum.TextXAlignment.Left

            BoxColor.Name = "BoxColor"
            BoxColor.Parent = ColorpickerTitle
            BoxColor.BackgroundColor3 = preset
            BoxColor.BorderSizePixel = 0
            BoxColor.Position = UDim2.new(1.60427809, 0, 0.214285716, 0)
            BoxColor.Size = UDim2.new(0, 41, 0, 23)

            BoxColorCorner.CornerRadius = UDim.new(0, 5)
            BoxColorCorner.Name = "BoxColorCorner"
            BoxColorCorner.Parent = BoxColor

            ConfirmBtn.Name = "ConfirmBtn"
            ConfirmBtn.Parent = ColorpickerTitle
            ConfirmBtn.BackgroundColor3 = HOVER_COLOR
            ConfirmBtn.BorderSizePixel = 0
            ConfirmBtn.Position = UDim2.new(1.25814295, 0, 1.09037197, 0)
            ConfirmBtn.Size = UDim2.new(0, 105, 0, 32)
            ConfirmBtn.AutoButtonColor = false
            ConfirmBtn.Text = ""

            ConfirmBtnCorner.CornerRadius = UDim.new(0, 5)
            ConfirmBtnCorner.Name = "ConfirmBtnCorner"
            ConfirmBtnCorner.Parent = ConfirmBtn

            ConfirmBtnTitle.Name = "ConfirmBtnTitle"
            ConfirmBtnTitle.Parent = ConfirmBtn
            ConfirmBtnTitle.BackgroundTransparency = 1
            ConfirmBtnTitle.Position = UDim2.new(0, 8, 0, 0)
            ConfirmBtnTitle.Size = UDim2.new(1, -8, 1, 0)
            ConfirmBtnTitle.Font = Enum.Font.Gotham
            ConfirmBtnTitle.Text = "Confirm"
            ConfirmBtnTitle.TextColor3 = WHITE
            ConfirmBtnTitle.TextSize = 14
            ConfirmBtnTitle.TextXAlignment = Enum.TextXAlignment.Left

            ColorpickerBtn.Name = "ColorpickerBtn"
            ColorpickerBtn.Parent = ColorpickerTitle
            ColorpickerBtn.BackgroundTransparency = 1
            ColorpickerBtn.Size = UDim2.new(0, 363, 0, 42)
            ColorpickerBtn.Text = ""

            RainbowToggle.Name = "RainbowToggle"
            RainbowToggle.Parent = ColorpickerTitle
            RainbowToggle.BackgroundColor3 = HOVER_COLOR
            RainbowToggle.BorderSizePixel = 0
            RainbowToggle.Position = UDim2.new(1.26349044, 0, 2.12684202, 0)
            RainbowToggle.Size = UDim2.new(0, 104, 0, 32)
            RainbowToggle.AutoButtonColor = false
            RainbowToggle.Text = ""

            RainbowToggleCorner.CornerRadius = UDim.new(0, 5)
            RainbowToggleCorner.Name = "RainbowToggleCorner"
            RainbowToggleCorner.Parent = RainbowToggle

            RainbowToggleTitle.Name = "RainbowToggleTitle"
            RainbowToggleTitle.Parent = RainbowToggle
            RainbowToggleTitle.BackgroundTransparency = 1
            RainbowToggleTitle.Position = UDim2.new(0, 8, 0, 0)
            RainbowToggleTitle.Size = UDim2.new(0, 55, 1, 0)
            RainbowToggleTitle.Font = Enum.Font.Gotham
            RainbowToggleTitle.Text = "Rainbow"
            RainbowToggleTitle.TextColor3 = WHITE
            RainbowToggleTitle.TextSize = 14
            RainbowToggleTitle.TextXAlignment = Enum.TextXAlignment.Left

            FrameRainbowToggle1.Name = "FrameRainbowToggle1"
            FrameRainbowToggle1.Parent = RainbowToggle
            FrameRainbowToggle1.BackgroundColor3 = TRACK_COLOR
            FrameRainbowToggle1.BorderSizePixel = 0
            FrameRainbowToggle1.Position = UDim2.new(0.649999976, 0, 0.186000004, 0)
            FrameRainbowToggle1.Size = UDim2.new(0, 37, 0, 18)

            FrameRainbowToggle1Corner.Name = "FrameRainbowToggle1Corner"
            FrameRainbowToggle1Corner.Parent = FrameRainbowToggle1

            FrameRainbowToggle2.Name = "FrameRainbowToggle2"
            FrameRainbowToggle2.Parent = FrameRainbowToggle1
            FrameRainbowToggle2.BackgroundColor3 = ROW_COLOR
            FrameRainbowToggle2.BorderSizePixel = 0
            FrameRainbowToggle2.Position = UDim2.new(0.0590000004, 0, 0.112999998, 0)
            FrameRainbowToggle2.Size = UDim2.new(0, 33, 0, 14)

            FrameRainbowToggle2Corner.Name = "FrameRainbowToggle2Corner"
            FrameRainbowToggle2Corner.Parent = FrameRainbowToggle2

            FrameRainbowToggle3.Name = "FrameRainbowToggle3"
            FrameRainbowToggle3.Parent = FrameRainbowToggle1
            FrameRainbowToggle3.BackgroundTransparency = 1
            FrameRainbowToggle3.BorderSizePixel = 0
            FrameRainbowToggle3.Size = UDim2.new(0, 37, 0, 18)
            Accent(FrameRainbowToggle3, "BackgroundColor3")

            FrameRainbowToggle3Corner.Name = "FrameRainbowToggle3Corner"
            FrameRainbowToggle3Corner.Parent = FrameRainbowToggle3

            FrameRainbowToggleCircle.Name = "FrameRainbowToggleCircle"
            FrameRainbowToggleCircle.Parent = FrameRainbowToggle1
            FrameRainbowToggleCircle.BackgroundColor3 = TRACK_COLOR
            FrameRainbowToggleCircle.BorderSizePixel = 0
            FrameRainbowToggleCircle.Position = UDim2.new(0.127000004, 0, 0.222000003, 0)
            FrameRainbowToggleCircle.Size = UDim2.new(0, 10, 0, 10)

            FrameRainbowToggleCircleCorner.Name = "FrameRainbowToggleCircleCorner"
            FrameRainbowToggleCircleCorner.Parent = FrameRainbowToggleCircle

            Color.Name = "Color"
            Color.Parent = ColorpickerTitle
            Color.BackgroundColor3 = Color3.fromHSV(ColorH, 1, 1)
            Color.BorderSizePixel = 0
            Color.Position = UDim2.new(0, 0, 0, 42)
            Color.Size = UDim2.new(0, 194, 0, 80)
            Color.ZIndex = 10
            Color.Image = "rbxassetid://4155801252"

            ColorCorner.CornerRadius = UDim.new(0, 3)
            ColorCorner.Name = "ColorCorner"
            ColorCorner.Parent = Color

            ColorSelection.Name = "ColorSelection"
            ColorSelection.Parent = Color
            ColorSelection.AnchorPoint = Vector2.new(0.5, 0.5)
            ColorSelection.BackgroundTransparency = 1
            ColorSelection.Position = UDim2.new(ColorS, 0, 1 - ColorV, 0)
            ColorSelection.Size = UDim2.new(0, 18, 0, 18)
            ColorSelection.ZIndex = 11
            ColorSelection.Image = "rbxassetid://4805639000"
            ColorSelection.ScaleType = Enum.ScaleType.Fit
            ColorSelection.Visible = false

            Hue.Name = "Hue"
            Hue.Parent = ColorpickerTitle
            Hue.BackgroundColor3 = WHITE
            Hue.BorderSizePixel = 0
            Hue.Position = UDim2.new(0, 202, 0, 42)
            Hue.Size = UDim2.new(0, 25, 0, 80)

            HueCorner.CornerRadius = UDim.new(0, 3)
            HueCorner.Name = "HueCorner"
            HueCorner.Parent = Hue

            HueGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 4)),
                ColorSequenceKeypoint.new(0.20, Color3.fromRGB(234, 255, 0)),
                ColorSequenceKeypoint.new(0.40, Color3.fromRGB(21, 255, 0)),
                ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(0.80, Color3.fromRGB(0, 17, 255)),
                ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 0, 251)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 4))
            })
            HueGradient.Rotation = 270
            HueGradient.Name = "HueGradient"
            HueGradient.Parent = Hue

            HueSelection.Name = "HueSelection"
            HueSelection.Parent = Hue
            HueSelection.AnchorPoint = Vector2.new(0.5, 0.5)
            HueSelection.BackgroundTransparency = 1
            HueSelection.Position = UDim2.new(0.48, 0, 1 - ColorH, 0)
            HueSelection.Size = UDim2.new(0, 18, 0, 18)
            HueSelection.Image = "rbxassetid://4805639000"
            HueSelection.Visible = false

            local function SetPickerOpen(open)
                ColorPickerToggled = open
                ColorSelection.Visible = open
                HueSelection.Visible = open
                Colorpicker:TweenSize(UDim2.new(0, 363, 0, open and 132 or 42), OUT, QUART, .2, true)
            end

            ColorpickerBtn.MouseButton1Click:Connect(function()
                SetPickerOpen(not ColorPickerToggled)
            end)

            local function UpdateColorPicker()
                BoxColor.BackgroundColor3 = Color3.fromHSV(ColorH, ColorS, ColorV)
                Color.BackgroundColor3 = Color3.fromHSV(ColorH, 1, 1)
                pcall(callback, BoxColor.BackgroundColor3)
            end

            local function StopDrags()
                if ColorInput then
                    ColorInput:Disconnect()
                    ColorInput = nil
                end
                if HueInput then
                    HueInput:Disconnect()
                    HueInput = nil
                end
            end

            pcall(callback, preset)

            Color.InputBegan:Connect(function(input)
                if not IsClick(input) or RainbowColorPicker then
                    return
                end
                StopDrags()
                ColorInput = RunService.RenderStepped:Connect(function()
                    local ColorX = math.clamp(Mouse.X - Color.AbsolutePosition.X, 0, Color.AbsoluteSize.X) / Color.AbsoluteSize.X
                    local ColorY = math.clamp(Mouse.Y - Color.AbsolutePosition.Y, 0, Color.AbsoluteSize.Y) / Color.AbsoluteSize.Y
                    ColorSelection.Position = UDim2.new(ColorX, 0, ColorY, 0)
                    ColorS = ColorX
                    ColorV = 1 - ColorY
                    UpdateColorPicker()
                end)
            end)

            Hue.InputBegan:Connect(function(input)
                if not IsClick(input) or RainbowColorPicker then
                    return
                end
                StopDrags()
                HueInput = RunService.RenderStepped:Connect(function()
                    local HueY = math.clamp(Mouse.Y - Hue.AbsolutePosition.Y, 0, Hue.AbsoluteSize.Y) / Hue.AbsoluteSize.Y
                    HueSelection.Position = UDim2.new(0.48, 0, HueY, 0)
                    ColorH = 1 - HueY
                    UpdateColorPicker()
                end)
            end)

            -- Global release, so letting go outside the box still ends the drag.
            UserInputService.InputEnded:Connect(function(input)
                if IsClick(input) then
                    StopDrags()
                end
            end)

            local function SetRainbowVisual(on)
                Tween(FrameRainbowToggle1, .3, {BackgroundTransparency = on and 1 or 0})
                Tween(FrameRainbowToggle2, .3, {BackgroundTransparency = on and 1 or 0})
                Tween(FrameRainbowToggle3, .3, {BackgroundTransparency = on and 0 or 1})
                Tween(FrameRainbowToggleCircle, .3, {BackgroundColor3 = on and WHITE or TRACK_COLOR})
                FrameRainbowToggleCircle:TweenPosition(
                    UDim2.new(on and 0.587 or 0.127000004, 0, 0.222000003, 0),
                    OUT, QUART, .2, true
                )
            end

            RainbowToggle.MouseButton1Click:Connect(function()
                RainbowColorPicker = not RainbowColorPicker
                StopDrags()
                SetRainbowVisual(RainbowColorPicker)

                if RainbowColorPicker then
                    OldToggleColor = BoxColor.BackgroundColor3
                    OldColor = Color.BackgroundColor3
                    OldColorSelectionPosition = ColorSelection.Position
                    OldHueSelectionPosition = HueSelection.Position

                    -- Own thread, cancelled on toggle-off, so fast double clicks
                    -- can't leave two rainbow loops running.
                    RainbowThread = task.spawn(function()
                        while RainbowColorPicker do
                            local c = Color3.fromHSV(lib.RainbowColorValue, 1, 1)
                            BoxColor.BackgroundColor3 = c
                            Color.BackgroundColor3 = c
                            ColorSelection.Position = UDim2.new(1, 0, 0, 0)
                            HueSelection.Position = UDim2.new(0.48, 0, 1 - lib.RainbowColorValue, 0)
                            pcall(callback, c)
                            task.wait()
                        end
                    end)
                else
                    if RainbowThread then
                        task.cancel(RainbowThread)
                        RainbowThread = nil
                    end
                    BoxColor.BackgroundColor3 = OldToggleColor
                    Color.BackgroundColor3 = OldColor
                    ColorSelection.Position = OldColorSelectionPosition
                    HueSelection.Position = OldHueSelectionPosition
                    pcall(callback, BoxColor.BackgroundColor3)
                end
            end)

            ConfirmBtn.MouseButton1Click:Connect(function()
                SetPickerOpen(false) -- also resets the open flag, so one click reopens it
            end)
        end

        function tabcontent:Label(text)
            local Label = Instance.new("TextButton")
            local LabelCorner = Instance.new("UICorner")
            local LabelTitle = Instance.new("TextLabel")

            Label.Name = "Label"
            Label.Parent = Tab
            Label.BackgroundColor3 = ROW_COLOR
            Label.BorderSizePixel = 0
            Label.Size = UDim2.new(0, 363, 0, 42)
            Label.AutoButtonColor = false
            Label.Text = ""

            LabelCorner.CornerRadius = UDim.new(0, 5)
            LabelCorner.Name = "LabelCorner"
            LabelCorner.Parent = Label

            LabelTitle.Name = "LabelTitle"
            LabelTitle.Parent = Label
            LabelTitle.BackgroundTransparency = 1
            LabelTitle.Position = UDim2.new(0.0358126722, 0, 0, 0)
            LabelTitle.Size = UDim2.new(0, 335, 0, 42)
            LabelTitle.Font = Enum.Font.Gotham
            LabelTitle.Text = text or ""
            LabelTitle.TextColor3 = WHITE
            LabelTitle.TextSize = 14
            LabelTitle.TextXAlignment = Enum.TextXAlignment.Left

            local label = {}
            function label:Set(newText)
                LabelTitle.Text = newText
            end
            return label
        end

        function tabcontent:Textbox(text, disapper, callback)
            local Textbox = Instance.new("Frame")
            local TextboxCorner = Instance.new("UICorner")
            local TextboxTitle = Instance.new("TextLabel")
            local TextboxFrame = Instance.new("Frame")
            local TextboxFrameCorner = Instance.new("UICorner")
            local TextBox = Instance.new("TextBox")

            Textbox.Name = "Textbox"
            Textbox.Parent = Tab
            Textbox.BackgroundColor3 = ROW_COLOR
            Textbox.BorderSizePixel = 0
            Textbox.ClipsDescendants = true
            Textbox.Size = UDim2.new(0, 363, 0, 42)

            TextboxCorner.CornerRadius = UDim.new(0, 5)
            TextboxCorner.Name = "TextboxCorner"
            TextboxCorner.Parent = Textbox

            TextboxTitle.Name = "TextboxTitle"
            TextboxTitle.Parent = Textbox
            TextboxTitle.BackgroundTransparency = 1
            TextboxTitle.Position = UDim2.new(0.0358126722, 0, 0, 0)
            TextboxTitle.Size = UDim2.new(0, 187, 0, 42)
            TextboxTitle.Font = Enum.Font.Gotham
            TextboxTitle.Text = text or ""
            TextboxTitle.TextColor3 = WHITE
            TextboxTitle.TextSize = 14
            TextboxTitle.TextXAlignment = Enum.TextXAlignment.Left

            TextboxFrame.Name = "TextboxFrame"
            TextboxFrame.Parent = TextboxTitle
            TextboxFrame.BackgroundColor3 = HOVER_COLOR
            TextboxFrame.BorderSizePixel = 0
            TextboxFrame.Position = UDim2.new(1.28877008, 0, 0.214285716, 0)
            TextboxFrame.Size = UDim2.new(0, 100, 0, 23)

            TextboxFrameCorner.CornerRadius = UDim.new(0, 5)
            TextboxFrameCorner.Name = "TextboxFrameCorner"
            TextboxFrameCorner.Parent = TextboxFrame

            TextBox.Parent = TextboxFrame
            TextBox.BackgroundTransparency = 1
            TextBox.Size = UDim2.new(0, 100, 0, 23)
            TextBox.Font = Enum.Font.Gotham
            TextBox.Text = ""
            TextBox.PlaceholderText = "..."
            TextBox.TextColor3 = WHITE
            TextBox.TextSize = 14
            TextBox.ClipsDescendants = true

            TextBox.FocusLost:Connect(function(enterPressed)
                if enterPressed and #TextBox.Text > 0 then
                    pcall(callback, TextBox.Text)
                    if disapper then
                        TextBox.Text = ""
                    end
                end
            end)
        end

        function tabcontent:Bind(text, keypreset, callback)
            local binding = false
            local Key = keypreset and keypreset.Name or "None"

            local Bind = Instance.new("TextButton")
            local BindCorner = Instance.new("UICorner")
            local BindTitle = Instance.new("TextLabel")
            local BindText = Instance.new("TextLabel")

            Bind.Name = "Bind"
            Bind.Parent = Tab
            Bind.BackgroundColor3 = ROW_COLOR
            Bind.BorderSizePixel = 0
            Bind.Size = UDim2.new(0, 363, 0, 42)
            Bind.AutoButtonColor = false
            Bind.Text = ""

            BindCorner.CornerRadius = UDim.new(0, 5)
            BindCorner.Name = "BindCorner"
            BindCorner.Parent = Bind

            BindTitle.Name = "BindTitle"
            BindTitle.Parent = Bind
            BindTitle.BackgroundTransparency = 1
            BindTitle.Position = UDim2.new(0.0358126722, 0, 0, 0)
            BindTitle.Size = UDim2.new(0, 187, 0, 42)
            BindTitle.Font = Enum.Font.Gotham
            BindTitle.Text = text or ""
            BindTitle.TextColor3 = WHITE
            BindTitle.TextSize = 14
            BindTitle.TextXAlignment = Enum.TextXAlignment.Left

            BindText.Name = "BindText"
            BindText.Parent = Bind
            BindText.BackgroundTransparency = 1
            BindText.Position = UDim2.new(0.0358126722, 0, 0, 0)
            BindText.Size = UDim2.new(0, 337, 0, 42)
            BindText.Font = Enum.Font.Gotham
            BindText.Text = Key
            BindText.TextColor3 = WHITE
            BindText.TextSize = 14
            BindText.TextXAlignment = Enum.TextXAlignment.Right

            AddHover(Bind)

            Bind.MouseButton1Click:Connect(function()
                if binding then
                    return
                end
                binding = true
                BindText.Text = "..."

                local input
                repeat
                    input = UserInputService.InputBegan:Wait()
                until input.UserInputType == Enum.UserInputType.Keyboard
                    or input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.MouseButton2
                    or input.UserInputType == Enum.UserInputType.Touch

                if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
                    Key = input.KeyCode.Name
                end
                -- Before, clicking instead of pressing a key left the text stuck on "..."
                BindText.Text = Key

                -- Wait a frame so the key you just bound doesn't also fire the callback.
                task.wait()
                binding = false
            end)

            UserInputService.InputBegan:Connect(function(current, gameProcessed)
                if not gameProcessed and not binding and current.KeyCode.Name == Key then
                    pcall(callback)
                end
            end)
        end

        return tabcontent
    end

    return tabhold
end

return lib
