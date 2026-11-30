-- VoidX Hub | Blox Fruits
-- Key-gated, loadstring-compatible
-- Place this file on your hosting (paste.ee, github raw, etc)
-- Buyers execute: loadstring(game:HttpGet("YOUR_RAW_URL"))()

local VALIDATE_URL = "https://voidx-server-production.up.railway.app/validate"

-- ============================================================
-- KEY GATE UI
-- ============================================================
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local TweenService = game:GetService("TweenService")

local function createKeyGate(onSuccess)
    local sg = Instance.new("ScreenGui")
    sg.Name = "VoidXKeyGate"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 999
    sg.Parent = lp.PlayerGui

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0, 360, 0, 200)
    bg.Position = UDim2.new(0.5, -180, 0.5, -100)
    bg.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
    bg.BorderSizePixel = 0
    bg.Parent = sg

    Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 10)

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(1, 0, 0, 3)
    accent.Position = UDim2.new(0, 0, 0, 0)
    accent.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
    accent.BorderSizePixel = 0
    accent.Parent = bg
    Instance.new("UICorner", accent).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "⬡ VOIDX HUB"
    title.TextColor3 = Color3.fromRGB(120, 60, 255)
    title.TextSize = 22
    title.Font = Enum.Font.GothamBold
    title.Parent = bg

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, 0, 0, 20)
    sub.Position = UDim2.new(0, 0, 0, 48)
    sub.BackgroundTransparency = 1
    sub.Text = "Enter your key to continue"
    sub.TextColor3 = Color3.fromRGB(120, 120, 140)
    sub.TextSize = 13
    sub.Font = Enum.Font.Gotham
    sub.Parent = bg

    local keyBox = Instance.new("TextBox")
    keyBox.Size = UDim2.new(0, 300, 0, 38)
    keyBox.Position = UDim2.new(0.5, -150, 0, 80)
    keyBox.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    keyBox.BorderSizePixel = 0
    keyBox.Text = ""
    keyBox.PlaceholderText = "VOIDX-XXXX-XXXX-XXXX"
    keyBox.TextColor3 = Color3.fromRGB(220, 220, 255)
    keyBox.PlaceholderColor3 = Color3.fromRGB(80, 80, 100)
    keyBox.TextSize = 14
    keyBox.Font = Enum.Font.Code
    keyBox.ClearTextOnFocus = false
    keyBox.Parent = bg
    Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 6)

    local submitBtn = Instance.new("TextButton")
    submitBtn.Size = UDim2.new(0, 300, 0, 36)
    submitBtn.Position = UDim2.new(0.5, -150, 0, 128)
    submitBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
    submitBtn.BorderSizePixel = 0
    submitBtn.Text = "ACTIVATE"
    submitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    submitBtn.TextSize = 14
    submitBtn.Font = Enum.Font.GothamBold
    submitBtn.Parent = bg
    Instance.new("UICorner", submitBtn).CornerRadius = UDim.new(0, 6)

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, 0, 0, 20)
    statusLabel.Position = UDim2.new(0, 0, 0, 170)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = ""
    statusLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
    statusLabel.TextSize = 12
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.Parent = bg

    local function setStatus(msg, color)
        statusLabel.Text = msg
        statusLabel.TextColor3 = color or Color3.fromRGB(255, 80, 80)
    end

    submitBtn.MouseButton1Click:Connect(function()
        local key = keyBox.Text:match("^%s*(.-)%s*$")
        if key == "" then
            setStatus("⚠ Enter a key first.")
            return
        end
        submitBtn.Text = "CHECKING..."
        submitBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)

        local username = lp.Name
        local ok, result = pcall(function()
            return game:HttpGet(VALIDATE_URL .. "?key=" .. key .. "&user=" .. username .. "&game=bloxfruits")
        end)

        if not ok then
            setStatus("⚠ Could not reach key server.")
            submitBtn.Text = "ACTIVATE"
            submitBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
            return
        end

        if result:find('"valid":true') then
            setStatus("✓ Key accepted!", Color3.fromRGB(80, 255, 120))
            task.wait(0.8)
            sg:Destroy()
            onSuccess()
        else
            setStatus("✗ Invalid or expired key.")
            submitBtn.Text = "ACTIVATE"
            submitBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
        end
    end)
end

-- ============================================================
-- MAIN HUB (runs after key accepted)
-- ============================================================
local function loadHub()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local lp = Players.LocalPlayer
    local char = lp.Character or lp.CharacterAdded:Wait()
    local root

    local function getRoot()
        char = lp.Character
        if char then root = char:FindFirstChild("HumanoidRootPart") end
    end
    getRoot()
    lp.CharacterAdded:Connect(getRoot)

    -- State
    local flyEnabled = false
    local noclipEnabled = false
    local speedVal = 50
    local infJump = false
    local infHealth = false
    local espEnabled = false
    local autoFarm = false
    local flyBody, flyGyro

    -- GUI
    local sg = Instance.new("ScreenGui")
    sg.Name = "VoidXHub"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 999
    sg.Parent = lp.PlayerGui

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 280, 0, 420)
    main.Position = UDim2.new(0.5, -140, 0.5, -210)
    main.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
    main.BorderSizePixel = 0
    main.Active = true
    main.Draggable = true
    main.Parent = sg
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

    -- Top bar
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 44)
    topBar.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
    topBar.BorderSizePixel = 0
    topBar.Parent = main
    Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

    local fix = Instance.new("Frame")
    fix.Size = UDim2.new(1, 0, 0.5, 0)
    fix.Position = UDim2.new(0, 0, 0.5, 0)
    fix.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
    fix.BorderSizePixel = 0
    fix.Parent = topBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -50, 1, 0)
    titleLbl.Position = UDim2.new(0, 10, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "⬡ VoidX Hub  |  Blox Fruits"
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextSize = 14
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = topBar

    local hideBtn = Instance.new("TextButton")
    hideBtn.Size = UDim2.new(0, 36, 0, 36)
    hideBtn.Position = UDim2.new(1, -40, 0.5, -18)
    hideBtn.BackgroundColor3 = Color3.fromRGB(80, 30, 180)
    hideBtn.Text = "–"
    hideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    hideBtn.TextSize = 18
    hideBtn.Font = Enum.Font.GothamBold
    hideBtn.BorderSizePixel = 0
    hideBtn.Parent = topBar
    Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

    local shown = true
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -20, 1, -54)
    content.Position = UDim2.new(0, 10, 0, 50)
    content.BackgroundTransparency = 1
    content.Parent = main

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = content

    hideBtn.MouseButton1Click:Connect(function()
        shown = not shown
        content.Visible = shown
        main.Size = shown and UDim2.new(0, 280, 0, 420) or UDim2.new(0, 280, 0, 44)
        hideBtn.Text = shown and "–" or "+"
    end)

    -- Toggle builder
    local function makeToggle(label, order, callback)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 36)
        row.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
        row.BorderSizePixel = 0
        row.LayoutOrder = order
        row.Parent = content
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -60, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = label
        lbl.TextColor3 = Color3.fromRGB(200, 200, 220)
        lbl.TextSize = 13
        lbl.Font = Enum.Font.Gotham
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local tog = Instance.new("TextButton")
        tog.Size = UDim2.new(0, 46, 0, 24)
        tog.Position = UDim2.new(1, -54, 0.5, -12)
        tog.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
        tog.Text = "OFF"
        tog.TextColor3 = Color3.fromRGB(150, 150, 170)
        tog.TextSize = 11
        tog.Font = Enum.Font.GothamBold
        tog.BorderSizePixel = 0
        tog.Parent = row
        Instance.new("UICorner", tog).CornerRadius = UDim.new(0, 12)

        local on = false
        tog.MouseButton1Click:Connect(function()
            on = not on
            tog.Text = on and "ON" or "OFF"
            tog.BackgroundColor3 = on and Color3.fromRGB(120, 60, 255) or Color3.fromRGB(50, 50, 70)
            tog.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 170)
            callback(on)
        end)
        return tog
    end

    -- Fly
    makeToggle("✦ Fly", 1, function(state)
        flyEnabled = state
        char = lp.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if state then
            flyBody = Instance.new("BodyVelocity")
            flyBody.Velocity = Vector3.zero
            flyBody.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBody.Parent = hrp
            flyGyro = Instance.new("BodyGyro")
            flyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            flyGyro.P = 1e4
            flyGyro.Parent = hrp
        else
            if flyBody then flyBody:Destroy() end
            if flyGyro then flyGyro:Destroy() end
        end
    end)

    -- NoClip
    makeToggle("✦ NoClip", 2, function(state)
        noclipEnabled = state
    end)

    -- Speed
    makeToggle("✦ Speed Hack  [×3]", 3, function(state)
        char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = state and speedVal or 16 end
    end)

    -- Inf Jump
    makeToggle("✦ Infinite Jump", 4, function(state)
        infJump = state
    end)

    -- Inf Health
    makeToggle("✦ Infinite Health", 5, function(state)
        infHealth = state
    end)

    -- ESP
    makeToggle("✦ Player ESP", 6, function(state)
        espEnabled = state
        for _, v in ipairs(workspace:GetDescendants()) do
            if v.Name == "VoidXESP" then v:Destroy() end
        end
    end)

    -- Auto Farm
    makeToggle("✦ Auto Farm", 7, function(state)
        autoFarm = state
    end)

    -- TP Nearest Fruit
    local tpBtn = Instance.new("TextButton")
    tpBtn.Size = UDim2.new(1, 0, 0, 36)
    tpBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
    tpBtn.Text = "⬡ TP to Nearest Fruit"
    tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    tpBtn.TextSize = 13
    tpBtn.Font = Enum.Font.GothamBold
    tpBtn.BorderSizePixel = 0
    tpBtn.LayoutOrder = 8
    tpBtn.Parent = content
    Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 6)

    tpBtn.MouseButton1Click:Connect(function()
        char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local closest, dist = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:find("Fruit") then
                local p = obj:GetPivot().Position
                local d = (hrp.Position - p).Magnitude
                if d < dist then closest = p dist = d end
            end
        end
        if closest then hrp.CFrame = CFrame.new(closest + Vector3.new(0, 3, 0)) end
    end)

    -- Watermark
    local wm = Instance.new("TextLabel")
    wm.Size = UDim2.new(1, 0, 0, 20)
    wm.BackgroundTransparency = 1
    wm.Text = "VoidX Hub  |  discord.gg/voidx"
    wm.TextColor3 = Color3.fromRGB(80, 60, 120)
    wm.TextSize = 11
    wm.Font = Enum.Font.Gotham
    wm.LayoutOrder = 9
    wm.Parent = content

    -- RunService loop
    RunService.Heartbeat:Connect(function(dt)
        char = lp.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")

        -- Fly
        if flyEnabled and flyBody and flyGyro and hrp then
            local cam = workspace.CurrentCamera
            local spd = 60
            local vel = Vector3.zero
            local ugs = UserInputService
            if ugs:IsKeyDown(Enum.KeyCode.W) then vel = vel + cam.CFrame.LookVector * spd end
            if ugs:IsKeyDown(Enum.KeyCode.S) then vel = vel - cam.CFrame.LookVector * spd end
            if ugs:IsKeyDown(Enum.KeyCode.A) then vel = vel - cam.CFrame.RightVector * spd end
            if ugs:IsKeyDown(Enum.KeyCode.D) then vel = vel + cam.CFrame.RightVector * spd end
            if ugs:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, spd, 0) end
            if ugs:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, spd, 0) end
            flyBody.Velocity = vel
            if vel.Magnitude > 0 then flyGyro.CFrame = CFrame.new(Vector3.zero, vel) end
        end

        -- NoClip
        if noclipEnabled then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end

        -- Inf Health
        if infHealth and hum then
            hum.Health = hum.MaxHealth
        end
    end)

    -- Inf Jump
    UserInputService.JumpRequest:Connect(function()
        if infJump then
            char = lp.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)

    -- ESP loop
    task.spawn(function()
        while task.wait(1) do
            if espEnabled then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= lp and plr.Character then
                        local root2 = plr.Character:FindFirstChild("HumanoidRootPart")
                        if root2 and not root2:FindFirstChild("VoidXESP") then
                            local bb = Instance.new("BillboardGui")
                            bb.Name = "VoidXESP"
                            bb.Size = UDim2.new(0, 80, 0, 30)
                            bb.AlwaysOnTop = true
                            bb.Parent = root2
                            local t = Instance.new("TextLabel")
                            t.Size = UDim2.new(1,0,1,0)
                            t.BackgroundTransparency = 1
                            t.Text = plr.Name
                            t.TextColor3 = Color3.fromRGB(120, 60, 255)
                            t.TextStrokeTransparency = 0
                            t.Font = Enum.Font.GothamBold
                            t.TextSize = 14
                            t.Parent = bb
                        end
                    end
                end
            end
        end
    end)

    -- Auto Farm loop
    task.spawn(function()
        while task.wait(0.5) do
            if autoFarm then
                char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then continue end
                local closest, dist = nil, math.huge
                for _, mob in ipairs(workspace:GetDescendants()) do
                    if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob:FindFirstChild("HumanoidRootPart") and mob ~= char then
                        local hum2 = mob:FindFirstChild("Humanoid")
                        if hum2 and hum2.Health > 0 then
                            local d = (hrp.Position - mob.HumanoidRootPart.Position).Magnitude
                            if d < dist then closest = mob dist = d end
                        end
                    end
                end
                if closest then
                    hrp.CFrame = CFrame.new(closest.HumanoidRootPart.Position + Vector3.new(0, 0, 3))
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool and tool:FindFirstChild("Handle") then
                        local atk = tool:FindFirstChild("Activated") or tool:FindFirstChildOfClass("RemoteEvent")
                        if atk then pcall(function() atk:FireServer() end) end
                    end
                end
            end
        end
    end)
end

-- Entry point
createKeyGate(loadHub)
