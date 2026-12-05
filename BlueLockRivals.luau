local loadstringFunc = loadstring
local library = loadstringFunc(game:HttpGet("https://raw.githubusercontent.com/InsomniaTM/SkidHub/main/SkidHub/SkidHubLib.lua"))()
local skidhub = library:Window("Blue Lock Rivals", Color3.fromRGB(255, 0, 0), Enum.KeyCode.RightControl)
local scripts = skidhub:Tab("Scripts")
local main = skidhub:Tab("Main")
local server = skidhub:Tab("Server")
local universal = skidhub:Tab("Universal")
local settings = skidhub:Tab("Settings")

local plr = game:GetService("Players").LocalPlayer
local laggerRunning = false
local kickPower = 100

local function findBall()
    local found = nil
    local function check(v)
        if v:IsA("BasePart") and string.find(string.lower(v.Name), "ball") then
            found = v
        end
    end
    for _, v in ipairs(game:GetService("Workspace"):GetChildren()) do
        check(v)
    end
    for _, v in ipairs(game:GetService("ReplicatedStorage"):GetChildren()) do
        check(v)
    end
    return found
end

local function findGoal()
    local found = nil
    local function check(v)
        if v:IsA("BasePart") and string.find(string.lower(v.Name), "goal") then
            found = v
        end
    end
    for _, v in ipairs(game:GetService("Workspace"):GetChildren()) do
        check(v)
    end
    for _, v in ipairs(game:GetService("ReplicatedStorage"):GetChildren()) do
        check(v)
    end
    return found
end

local function findNearestPlayerHrp()
    local cam = workspace.CurrentCamera
    local target = nil
    local best = 9999
    for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
        if player ~= plr and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local dist = (cam.CFrame.Position - hrp.Position).Magnitude
                if dist < best then
                    best = dist
                    target = hrp
                end
            end
        end
    end
    return target
end

-- ESP
main:Toggle("ESP", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.5) do
            local on = lw.toggle("ESP", true)
            local color = lw.color("ESP Box Color", Color3.fromRGB(255, 0, 0))
            for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
                if player ~= plr then
                    if player.Character then
                        lw.esp(player.Character, on and { color = color, distance = true } or false)
                    end
                end
            end
        end
    end)
end)

-- God Mode
main:Toggle("God Mode", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.5) do
            local char = game:GetService("Players").LocalPlayer.Character
            local hum = char and char:FindFirstChild("Humanoid")
            if hum then
                hum.MaxHealth = 99999
                hum.Health = 99999
            end
        end
    end)
end)

-- Fly
main:Toggle("Fly", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.1) do
            if not enabled then
                break
            end
            local char = game:GetService("Players").LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local body = Instance.new("BodyVelocity")
                    body.maxForce = Vector3.new(10000000, 10000000, 10000000)
                    body.Velocity = Vector3.new(0, 100, 0)
                    body.Parent = hrp
                end
            end
        end
    end)
end)

-- Auto Aim
main:Toggle("Auto Aim", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.1) do
            if not enabled then
                break
            end
            local cam = workspace.CurrentCamera
            local target = nil
            local best = 9999
            for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
                if player ~= plr and player.Character then
                    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local dist = (cam.CFrame.Position - hrp.Position).Magnitude
                        if dist < best then
                            best = dist
                            target = hrp
                        end
                    end
                end
            end
            if target then
                cam.CFrame = CFrame.lookAt(cam.CFrame.Position, target.Position)
            end
        end
    end)
end)

-- Fullbright
main:Toggle("Fullbright", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.5) do
            if not enabled then
                break
            end
            local lighting = game:GetService("Lighting")
            lighting.Ambient = Color3.fromRGB(255, 255, 255)
            lighting.OutAmbient = Color3.fromRGB(255, 255, 255)
            lighting.Brightness = 2
            lighting.ColorShift_Top = Color3.fromRGB(255, 255, 255)
            lighting.ColorShift_Bottom = Color3.fromRGB(255, 255, 255)
        end
    end)
end)

-- NoClip
main:Toggle("NoClip", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.1) do
            if not enabled then
                break
            end
            local char = game:GetService("Players").LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetChildren()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end
    end)
end)

-- Teleport to Nearest
main:Toggle("Teleport to Nearest", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.1) do
            if not enabled then
                break
            end
            local char = game:GetService("Players").LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local cam = workspace.CurrentCamera
                local target = nil
                local best = 9999
                for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
                    if player ~= plr and player.Character then
                        local targetHrp = player.Character:FindFirstChild("HumanoidRootPart")
                        if targetHrp then
                            local dist = (cam.CFrame.Position - targetHrp.Position).Magnitude
                            if dist < best then
                                best = dist
                                target = targetHrp
                            end
                        end
                    end
                end
                if target then
                    hrp.CFrame = CFrame.lookAt(hrp.Position, target.Position)
                end
            end
        end
    end)
end)

-- Strength
main:Toggle("Strength", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.5) do
            if not enabled then
                break
            end
            local hum = game:GetService("Players").LocalPlayer.Character and game:GetService("Players").LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then
                hum.WalkSpeed = 100
            end
        end
    end)
end)

-- Player List
main:Toggle("Player List", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.5) do
            if not enabled then
                break
            end
            local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
            local screen = playerGui:FindFirstChild("PlayerListGui") or Instance.new("ScreenGui", playerGui)
            screen.Name = "PlayerListGui"
            local frame = screen:FindFirstChild("Frame") or Instance.new("Frame", screen)
            frame.Size = UDim2.new(0, 200, 0, 300)
            frame.Position = UDim2.new(0, 0, 0.5, 0, 0)
            frame.BackgroundTransparency = 0.5
            local label = frame:FindFirstChild("List") or Instance.new("TextLabel", frame)
            label.Size = UDim2.new(1, 0, 1, 0)
            local lines = {}
            for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
                table.insert(lines, p.Name .. " | HP: " .. (p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health or 0))
            end
            label.Text = table.concat(lines, "\n")
        end
    end)
end)

-- Super Jump
main:Toggle("Super Jump", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.5) do
            if not enabled then
                break
            end
            local hum = game:GetService("Players").LocalPlayer.Character and game:GetService("Players").LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then
                hum.JumpPower = 999
            end
        end
    end)
end)

-- Teleport to Ball
main:Toggle("Teleport to Ball", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.2) do
            if not enabled then
                break
            end
            local ball = findBall()
            local char = game:GetService("Players").LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if ball and hrp then
                hrp.CFrame = CFrame.lookAt(hrp.Position, ball.Position)
            end
        end
    end)
end)

-- Kick Power
main:Slider("Kick Power", 1, 200, 1, function(power)
    kickPower = power
end)

-- Auto Kick
main:Toggle("Auto Kick", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.2) do
            if not enabled then
                break
            end
            local ball = findBall()
            if ball and ball:IsA("BasePart") then
                local cam = workspace.CurrentCamera
                local target = nil
                local best = 9999
                for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
                    if player ~= plr and player.Character then
                        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local dist = (cam.CFrame.Position - hrp.Position).Magnitude
                            if dist < best then
                                best = dist
                                target = hrp
                            end
                        end
                    end
                end
                if target then
                    ball.Velocity = (ball.Position - target.Position).Unit * kickPower
                end
            end
        end
    end)
end)

-- No Ragdoll
main:Toggle("No Ragdoll", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.5) do
            if not enabled then
                break
            end
            local char = game:GetService("Players").LocalPlayer.Character
            if char then
                for _, c in ipairs(char:GetDescendants()) do
                    if c:IsA("Constraint") and string.find(string.lower(c.Name), "ragdoll") then
                        pcall(function()
                            c.Enabled = false
                        end)
                    end
                end
            end
        end
    end)
end)

-- Auto Pass
main:Toggle("Auto Pass", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.2) do
            if not enabled then
                break
            end
            local ball = findBall()
            local target = findNearestPlayerHrp()
            if ball and ball:IsA("BasePart") and target then
                ball.Velocity = (ball.Position - target.Position).Unit * kickPower
            end
        end
    end)
end)

-- Ball ESP
main:Toggle("Ball ESP", false, function(enabled)
    task.spawn(function()
        while task.wait(0.5) do
            local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
            local billboard = playerGui:FindFirstChild("BallESP")
            if not enabled then
                if billboard then
                    billboard:Destroy()
                end
                break
            end
            local ball = findBall()
            if ball and ball:IsA("BasePart") then
                if not billboard then
                    billboard = Instance.new("BillboardGui", playerGui)
                    billboard.Name = "BallESP"
                    billboard.StudsOffset = Vector3.new(0, 20, 0)
                    local label = Instance.new("TextLabel", billboard)
                    label.Name = "Ball"
                    label.Size = UDim2.new(0, 200, 0, 50)
                    label.BackgroundTransparency = 1
                    label.TextColor3 = Color3.fromRGB(255, 0, 0)
                    label.Text = "Ball"
                end
                billboard.Adornee = ball
                billboard.CFrame = CFrame.new(ball.Position + Vector3.new(0, 20, 0))
            end
        end
    end)
end)

-- Auto Shot
main:Toggle("Auto Shot", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.2) do
            if not enabled then
                break
            end
            local ball = findBall()
            local target = findNearestPlayerHrp()
            if ball and ball:IsA("BasePart") and target then
                ball.Velocity = (ball.Position - target.Position).Unit * kickPower
            end
        end
    end)
end)

-- Auto Goal
main:Toggle("Auto Goal", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.2) do
            if not enabled then
                break
            end
            local ball = findBall()
            local goal = findGoal()
            if ball and ball:IsA("BasePart") and goal and goal:IsA("BasePart") then
                ball.Velocity = (goal.Position - ball.Position).Unit * kickPower
            end
        end
    end)
end)

-- Teleport to Goal
main:Toggle("Teleport to Goal", false, function(enabled)
    if not enabled then
        return
    end
    task.spawn(function()
        while task.wait(0.5) do
            if not enabled then
                break
            end
            local goal = findGoal()
            local char = game:GetService("Players").LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if goal and hrp then
                hrp.CFrame = CFrame.lookAt(hrp.Position, goal.Position)
            end
        end
    end)
end)

-- scripts tab
scripts:Button("Load Game Client Controller", function()
    print("Loading Game Client Controller...")
end)

-- server lagger
server:Toggle("Server Lagger", false, function(enabled)
    laggerRunning = enabled
    if enabled then
        task.spawn(function()
            while laggerRunning do
                task.wait(0.005)
                pcall(function()
                    local rs = game:GetService("ReplicatedStorage")
                    for _, v in ipairs(rs:GetChildren()) do
                        if v:IsA("RemoteEvent") then
                            lw.fire(v)
                            lw.fire(v)
                            lw.fire(v)
                            lw.fire(v)
                            lw.fire(v)
                        end
                    end
                end)
            end
        end)
    end
end)

server:Button("Stop Lagger", function()
    laggerRunning = false
end)

-- universal
universal:Textbox("Textbox", true, function(test)
    print(test)
end)

universal:Bind("Bind", Enum.KeyCode.RightShift, function()
    print("This legit does nothing yet bruh wtf u doing")
end)

-- settings
settings:Button("Destroy UI", function()
    local ui = game:GetService("CoreGui"):FindFirstChild("ui")
    if ui then
        ui:Destroy()
    end
end)

settings:Colorpicker("Change UI Color", Color3.fromRGB(44, 120, 224), function(t)
    library:ChangePresetColor(Color3.fromRGB(t.R * 255, t.G * 255, t.B * 255))
end)
