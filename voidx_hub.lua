-- VoidX Hub | Blox Fruits
-- Key-gated, loadstring-compatible
-- Execute: loadstring(game:HttpGet("YOUR_RAW_URL"))()

local VALIDATE_URL = "https://voidx-server-production.up.railway.app/validate"

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")
local lp           = Players.LocalPlayer

local function makeDraggable(frame, handle)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = inp.Position
            startPos  = frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function roundFrame(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(120, 60, 255)
    s.Thickness = thickness or 1.5
    s.Transparency = 0.5
    s.Parent = parent
    return s
end

local function label(parent, text, size, color, font, xa)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextSize = size or 13
    l.TextColor3 = color or Color3.fromRGB(220, 220, 255)
    l.Font = font or Enum.Font.Gotham
    l.TextXAlignment = xa or Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function createKeyGate(onSuccess)
    local sg = Instance.new("ScreenGui")
    sg.Name = "VoidXKeyGate"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 1000
    sg.Parent = lp.PlayerGui

    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.55
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 1
    overlay.Parent = sg

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 400, 0, 240)
    card.Position = UDim2.new(0.5, -200, 0.5, -120)
    card.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
    card.BorderSizePixel = 0
    card.ZIndex = 2
    card.Active = true
    card.Parent = sg
    roundFrame(card, 14)
    stroke(card, Color3.fromRGB(120, 60, 255), 1.5)

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(1, 0, 0, 4)
    accentBar.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 3
    accentBar.Parent = card
    roundFrame(accentBar, 14)

    local titleLbl = label(card, "VOIDX HUB", 22, Color3.fromRGB(160, 90, 255), Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    titleLbl.Size = UDim2.new(1, 0, 0, 30)
    titleLbl.Position = UDim2.new(0, 0, 0, 24)
    titleLbl.ZIndex = 3

    local subLbl = label(card, "Enter your activation key to continue", 12, Color3.fromRGB(100, 90, 130), Enum.Font.Gotham, Enum.TextXAlignment.Center)
    subLbl.Size = UDim2.new(1, 0, 0, 20)
    subLbl.Position = UDim2.new(0, 0, 0, 56)
    subLbl.ZIndex = 3

    local div = Instance.new("Frame")
    div.Size = UDim2.new(0, 300, 0, 1)
    div.Position = UDim2.new(0.5, -150, 0, 82)
    div.BackgroundColor3 = Color3.fromRGB(50, 30, 90)
    div.BorderSizePixel = 0
    div.ZIndex = 3
    div.Parent = card

    local boxBg = Instance.new("Frame")
    boxBg.Size = UDim2.new(0, 340, 0, 42)
    boxBg.Position = UDim2.new(0.5, -170, 0, 100)
    boxBg.BackgroundColor3 = Color3.fromRGB(14, 14, 22)
    boxBg.BorderSizePixel = 0
    boxBg.ZIndex = 3
    boxBg.Parent = card
    roundFrame(boxBg, 8)
    stroke(boxBg, Color3.fromRGB(80, 40, 160), 1)

    local keyBox = Instance.new("TextBox")
    keyBox.Size = UDim2.new(1, -16, 1, 0)
    keyBox.Position = UDim2.new(0, 8, 0, 0)
    keyBox.BackgroundTransparency = 1
    keyBox.Text = ""
    keyBox.PlaceholderText = "VOIDX-XXXX-XXXX-XXXX"
    keyBox.TextColor3 = Color3.fromRGB(220, 200, 255)
    keyBox.PlaceholderColor3 = Color3.fromRGB(70, 60, 100)
    keyBox.TextSize = 14
    keyBox.Font = Enum.Font.Code
    keyBox.ClearTextOnFocus = false
    keyBox.ZIndex = 4
    keyBox.Parent = boxBg

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 340, 0, 40)
    btn.Position = UDim2.new(0.5, -170, 0, 154)
    btn.BackgroundColor3 = Color3.fromRGB(100, 40, 220)
    btn.Text = "ACTIVATE"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.ZIndex = 3
    btn.Parent = card
    roundFrame(btn, 8)

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(130, 60, 255)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(100, 40, 220)}):Play()
    end)

    local statusLbl = label(card, "", 12, Color3.fromRGB(255, 80, 80), Enum.Font.Gotham, Enum.TextXAlignment.Center)
    statusLbl.Size = UDim2.new(1, 0, 0, 20)
    statusLbl.Position = UDim2.new(0, 0, 0, 202)
    statusLbl.ZIndex = 3

    local footerLbl = label(card, "discord.gg/voidx", 10, Color3.fromRGB(60, 50, 90), Enum.Font.Gotham, Enum.TextXAlignment.Center)
    footerLbl.Size = UDim2.new(1, 0, 0, 16)
    footerLbl.Position = UDim2.new(0, 0, 1, -18)
    footerLbl.ZIndex = 3

    makeDraggable(card, card)

    card.Position = UDim2.new(0.5, -200, 0.5, -80)
    card.BackgroundTransparency = 1
    TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -200, 0.5, -120),
        BackgroundTransparency = 0
    }):Play()

    local function setStatus(msg, color)
        statusLbl.Text = msg
        statusLbl.TextColor3 = color or Color3.fromRGB(255, 80, 80)
    end

    btn.MouseButton1Click:Connect(function()
        local key = keyBox.Text:match("^%s*(.-)%s*$")
        if key == "" then setStatus("  Enter a key first.") return end
        btn.Text = "CHECKING..."
        btn.BackgroundColor3 = Color3.fromRGB(50, 30, 80)
        local username = lp.Name
        local ok, result = pcall(function()
            return game:HttpGet(VALIDATE_URL .. "?key=" .. key .. "&user=" .. username .. "&game=bloxfruits")
        end)
        if not ok then
            setStatus("  Could not reach key server.")
            btn.Text = "ACTIVATE"
            btn.BackgroundColor3 = Color3.fromRGB(100, 40, 220)
            return
        end
        if result:find('"valid":true') then
            setStatus("  Key accepted!", Color3.fromRGB(80, 255, 140))
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40, 160, 80)}):Play()
            btn.Text = "ACTIVATED"
            task.wait(0.9)
            TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {BackgroundTransparency = 1}):Play()
            TweenService:Create(overlay, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
            task.wait(0.3)
            sg:Destroy()
            onSuccess()
        else
            local reason = result:find("expired") and "  Key expired." or result:find("wrong_user") and "  Key locked to another user." or "  Invalid key."
            setStatus(reason)
            btn.Text = "ACTIVATE"
            btn.BackgroundColor3 = Color3.fromRGB(100, 40, 220)
            local orig = card.Position
            for i = 1, 4 do
                TweenService:Create(card, TweenInfo.new(0.04), {Position = UDim2.new(orig.X.Scale, orig.X.Offset + (i%2==0 and 6 or -6), orig.Y.Scale, orig.Y.Offset)}):Play()
                task.wait(0.05)
            end
            TweenService:Create(card, TweenInfo.new(0.04), {Position = orig}):Play()
        end
    end)
end

local function loadHub()
    local char = lp.Character or lp.CharacterAdded:Wait()
    lp.CharacterAdded:Connect(function() char = lp.Character end)

    local flyEnabled, noclipEnable, infJump, infHealth, espEnabled, autoFarm = false, false, false, false, false, false
    local flyBody, flyGyro

    local sg = Instance.new("ScreenGui")
    sg.Name = "VoidXHub"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 999
    sg.Parent = lp.PlayerGui

    local win = Instance.new("Frame")
    win.Size = UDim2.new(0, 300, 0, 460)
    win.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
    win.BorderSizePixel = 0
    win.Active = true
    win.Parent = sg
    roundFrame(win, 12)
    stroke(win, Color3.fromRGB(100, 50, 220), 1.5)
    win.Position = UDim2.new(0, -320, 0.5, -230)
    TweenService:Create(win, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0, 24, 0.5, -230)}):Play()

    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 48)
    topBar.BackgroundColor3 = Color3.fromRGB(100, 40, 220)
    topBar.BorderSizePixel = 0
    topBar.ZIndex = 2
    topBar.Parent = win
    roundFrame(topBar, 12)
    local topFix = Instance.new("Frame")
    topFix.Size = UDim2.new(1, 0, 0.5, 0)
    topFix.Position = UDim2.new(0, 0, 0.5, 0)
    topFix.BackgroundColor3 = Color3.fromRGB(100, 40, 220)
    topFix.BorderSizePixel = 0
    topFix.ZIndex = 2
    topFix.Parent = topBar

    local logoBox = Instance.new("Frame")
    logoBox.Size = UDim2.new(0, 32, 0, 32)
    logoBox.Position = UDim2.new(0, 10, 0.5, -16)
    logoBox.BackgroundColor3 = Color3.fromRGB(60, 10, 160)
    logoBox.BorderSizePixel = 0
    logoBox.ZIndex = 3
    logoBox.Parent = topBar
    roundFrame(logoBox, 6)
    local logoLbl = Instance.new("TextLabel")
    logoLbl.Size = UDim2.new(1, 0, 1, 0)
    logoLbl.BackgroundTransparency = 1
    logoLbl.Text = "V"
    logoLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    logoLbl.TextSize = 18
    logoLbl.Font = Enum.Font.GothamBold
    logoLbl.ZIndex = 4
    logoLbl.Parent = logoBox

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(0, 160, 1, 0)
    titleLbl.Position = UDim2.new(0, 50, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "VoidX Hub"
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextSize = 15
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 3
    titleLbl.Parent = topBar

    local gameLbl = Instance.new("TextLabel")
    gameLbl.Size = UDim2.new(0, 160, 0, 14)
    gameLbl.Position = UDim2.new(0, 50, 0, 26)
    gameLbl.BackgroundTransparency = 1
    gameLbl.Text = "Blox Fruits"
    gameLbl.TextColor3 = Color3.fromRGB(200, 170, 255)
    gameLbl.TextSize = 11
    gameLbl.Font = Enum.Font.Gotham
    gameLbl.TextXAlignment = Enum.TextXAlignment.Left
    gameLbl.ZIndex = 3
    gameLbl.Parent = topBar

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 28, 0, 28)
    minBtn.Position = UDim2.new(1, -36, 0.5, -14)
    minBtn.BackgroundColor3 = Color3.fromRGB(60, 10, 160)
    minBtn.Text = "-"
    minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minBtn.TextSize = 16
    minBtn.Font = Enum.Font.GothamBold
    minBtn.BorderSizePixel = 0
    minBtn.ZIndex = 4
    minBtn.Parent = topBar
    roundFrame(minBtn, 6)

    makeDraggable(win, topBar)

    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -16, 1, -60)
    scrollFrame.Position = UDim2.new(0, 8, 0, 54)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 3
    scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(120, 60, 255)
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.Parent = win

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = scrollFrame

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.Parent = scrollFrame

    local function sectionHeader(text, order)
        local lbl2 = Instance.new("TextLabel")
        lbl2.Size = UDim2.new(1, 0, 0, 22)
        lbl2.BackgroundTransparency = 1
        lbl2.Text = text
        lbl2.TextColor3 = Color3.fromRGB(120, 60, 255)
        lbl2.TextSize = 11
        lbl2.Font = Enum.Font.GothamBold
        lbl2.TextXAlignment = Enum.TextXAlignment.Left
        lbl2.LayoutOrder = order
        lbl2.Parent = scrollFrame
        return lbl2
    end

    local function makeToggle(icon, text, order, callback)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 40)
        row.BackgroundColor3 = Color3.fromRGB(13, 13, 20)
        row.BorderSizePixel = 0
        row.LayoutOrder = order
        row.Parent = scrollFrame
        roundFrame(row, 8)
        stroke(row, Color3.fromRGB(30, 20, 60), 1)
        local iconBg = Instance.new("Frame")
        iconBg.Size = UDim2.new(0, 28, 0, 28)
        iconBg.Position = UDim2.new(0, 8, 0.5, -14)
        iconBg.BackgroundColor3 = Color3.fromRGB(30, 15, 70)
        iconBg.BorderSizePixel = 0
        iconBg.Parent = row
        roundFrame(iconBg, 6)
        local iconLbl = Instance.new("TextLabel")
        iconLbl.Size = UDim2.new(1, 0, 1, 0)
        iconLbl.BackgroundTransparency = 1
        iconLbl.Text = icon
        iconLbl.TextColor3 = Color3.fromRGB(160, 100, 255)
        iconLbl.TextSize = 14
        iconLbl.Font = Enum.Font.GothamBold
        iconLbl.Parent = iconBg
        local textLbl = Instance.new("TextLabel")
        textLbl.Size = UDim2.new(1, -90, 1, 0)
        textLbl.Position = UDim2.new(0, 44, 0, 0)
        textLbl.BackgroundTransparency = 1
        textLbl.Text = text
        textLbl.TextColor3 = Color3.fromRGB(200, 195, 220)
        textLbl.TextSize = 13
        textLbl.Font = Enum.Font.Gotham
        textLbl.TextXAlignment = Enum.TextXAlignment.Left
        textLbl.Parent = row
        local togBg = Instance.new("Frame")
        togBg.Size = UDim2.new(0, 46, 0, 24)
        togBg.Position = UDim2.new(1, -54, 0.5, -12)
        togBg.BackgroundColor3 = Color3.fromRGB(30, 25, 50)
        togBg.BorderSizePixel = 0
        togBg.Parent = row
        roundFrame(togBg, 12)
        local togBtn = Instance.new("TextButton")
        togBtn.Size = UDim2.new(1, 0, 1, 0)
        togBtn.BackgroundTransparency = 1
        togBtn.Text = "OFF"
        togBtn.TextColor3 = Color3.fromRGB(100, 90, 130)
        togBtn.TextSize = 10
        togBtn.Font = Enum.Font.GothamBold
        togBtn.Parent = togBg
        local rowBtn = Instance.new("TextButton")
        rowBtn.Size = UDim2.new(1, 0, 1, 0)
        rowBtn.BackgroundTransparency = 1
        rowBtn.Text = ""
        rowBtn.Parent = row
        local on = false
        local function toggle()
            on = not on
            TweenService:Create(togBg, TweenInfo.new(0.2), {BackgroundColor3 = on and Color3.fromRGB(100, 40, 220) or Color3.fromRGB(30, 25, 50)}):Play()
            togBtn.Text = on and "ON" or "OFF"
            togBtn.TextColor3 = on and Color3.fromRGB(220, 200, 255) or Color3.fromRGB(100, 90, 130)
            TweenService:Create(iconBg, TweenInfo.new(0.2), {BackgroundColor3 = on and Color3.fromRGB(60, 20, 140) or Color3.fromRGB(30, 15, 70)}):Play()
            callback(on)
        end
        rowBtn.MouseButton1Click:Connect(toggle)
        togBtn.MouseButton1Click:Connect(toggle)
    end

    local function makeAction(icon, text, order, callback)
        local btn2 = Instance.new("TextButton")
        btn2.Size = UDim2.new(1, 0, 0, 40)
        btn2.BackgroundColor3 = Color3.fromRGB(80, 30, 180)
        btn2.Text = icon .. "  " .. text
        btn2.TextColor3 = Color3.fromRGB(220, 200, 255)
        btn2.TextSize = 13
        btn2.Font = Enum.Font.GothamBold
        btn2.BorderSizePixel = 0
        btn2.LayoutOrder = order
        btn2.Parent = scrollFrame
        roundFrame(btn2, 8)
        btn2.MouseEnter:Connect(function() TweenService:Create(btn2, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(120, 60, 255)}):Play() end)
        btn2.MouseLeave:Connect(function() TweenService:Create(btn2, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(80, 30, 180)}):Play() end)
        btn2.MouseButton1Click:Connect(callback)
    end

    local shown = true
    minBtn.MouseButton1Click:Connect(function()
        shown = not shown
        scrollFrame.Visible = shown
        TweenService:Create(win, TweenInfo.new(0.2), {Size = shown and UDim2.new(0, 300, 0, 460) or UDim2.new(0, 300, 0, 48)}):Play()
        minBtn.Text = shown and "-" or "+"
    end)

    sectionHeader("  MOVEMENT", 0)
    makeToggle("FLY", "Fly (WASD + Space/Ctrl)", 1, function(state)
        flyEnabled = state
        char = lp.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if state then
            flyBody = Instance.new("BodyVelocity"); flyBody.Velocity = Vector3.zero; flyBody.MaxForce = Vector3.new(1e5,1e5,1e5); flyBody.Parent = hrp
            flyGyro = Instance.new("BodyGyro"); flyGyro.MaxTorque = Vector3.new(1e5,1e5,1e5); flyGyro.P = 1e4; flyGyro.Parent = hrp
        else
            if flyBody then flyBody:Destroy(); flyBody = nil end
            if flyGyro then flyGyro:Destroy(); flyGyro = nil end
        end
    end)
    makeToggle("NC", "NoClip", 2, function(state) noclipEnable = state end)
    makeToggle("SPD", "Speed Hack x3", 3, function(state)
        char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = state and 50 or 16 end
    end)
    makeToggle("INF", "Infinite Jump", 4, function(state) infJump = state end)

    sectionHeader("  COMBAT", 10)
    makeToggle("HP", "Infinite Health", 11, function(state) infHealth = state end)
    makeToggle("ESP", "Player ESP", 12, function(state)
        espEnabled = state
        for _, v in ipairs(workspace:GetDescendants()) do
            if v.Name == "VoidXESP" then v:Destroy() end
        end
    end)
    makeToggle("ATK", "Auto Farm", 13, function(state) autoFarm = state end)

    sectionHeader("  UTILITY", 20)
    makeAction("FRT", "TP to Nearest Fruit", 21, function()
        char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local closest, dist = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:find("Fruit") then
                local p = obj:GetPivot().Position
                local d = (hrp.Position - p).Magnitude
                if d < dist then closest = p; dist = d end
            end
        end
        if closest then hrp.CFrame = CFrame.new(closest + Vector3.new(0,3,0)) end
    end)
    makeAction("SEA", "TP to Sea Event", 22, function()
        char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and (obj.Name:lower():find("raid") or obj.Name:lower():find("event") or obj.Name:lower():find("ship")) then
                hrp.CFrame = CFrame.new(obj:GetPivot().Position + Vector3.new(0,5,0)); return
            end
        end
    end)

    local footerFrame = Instance.new("Frame")
    footerFrame.Size = UDim2.new(1, 0, 0, 24)
    footerFrame.Position = UDim2.new(0, 0, 1, -24)
    footerFrame.BackgroundColor3 = Color3.fromRGB(12, 8, 24)
    footerFrame.BorderSizePixel = 0
    footerFrame.ZIndex = 2
    footerFrame.Parent = win
    roundFrame(footerFrame, 12)
    local footFix = Instance.new("Frame")
    footFix.Size = UDim2.new(1, 0, 0.5, 0)
    footFix.BackgroundColor3 = Color3.fromRGB(12, 8, 24)
    footFix.BorderSizePixel = 0
    footFix.ZIndex = 2
    footFix.Parent = footerFrame
    local footLbl = Instance.new("TextLabel")
    footLbl.Size = UDim2.new(1, 0, 1, 0)
    footLbl.BackgroundTransparency = 1
    footLbl.Text = "VoidX Hub  discord.gg/voidx"
    footLbl.TextColor3 = Color3.fromRGB(80, 55, 130)
    footLbl.TextSize = 10
    footLbl.Font = Enum.Font.Gotham
    footLbl.ZIndex = 3
    footLbl.Parent = footerFrame

    RunService.Heartbeat:Connect(function()
        char = lp.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if flyEnabled and flyBody and flyGyro and hrp then
            local cam = workspace.CurrentCamera
            local spd = 65
            local vel = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then vel += cam.CFrame.LookVector * spd end
            if UIS:IsKeyDown(Enum.KeyCode.S) then vel -= cam.CFrame.LookVector * spd end
            if UIS:IsKeyDown(Enum.KeyCode.A) then vel -= cam.CFrame.RightVector * spd end
            if UIS:IsKeyDown(Enum.KeyCode.D) then vel += cam.CFrame.RightVector * spd end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then vel += Vector3.new(0,spd,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vel -= Vector3.new(0,spd,0) end
            flyBody.Velocity = vel
            if vel.Magnitude > 0 then flyGyro.CFrame = CFrame.new(Vector3.zero, vel) end
        end
        if noclipEnable then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
        if infHealth and hum then hum.Health = hum.MaxHealth end
    end)

    UIS.JumpRequest:Connect(function()
        if infJump then
            char = lp.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)

    task.spawn(function()
        while task.wait(1) do
            if espEnabled then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= lp and plr.Character then
                        local root2 = plr.Character:FindFirstChild("HumanoidRootPart")
                        if root2 and not root2:FindFirstChild("VoidXESP") then
                            local bb = Instance.new("BillboardGui"); bb.Name = "VoidXESP"; bb.Size = UDim2.new(0,90,0,36); bb.AlwaysOnTop = true; bb.Parent = root2
                            local t = Instance.new("TextLabel"); t.Size = UDim2.new(1,0,0.6,0); t.BackgroundTransparency = 1; t.Text = plr.Name; t.TextColor3 = Color3.fromRGB(160,100,255); t.TextStrokeTransparency = 0.5; t.Font = Enum.Font.GothamBold; t.TextSize = 14; t.Parent = bb
                            local hb = plr.Character:FindFirstChildOfClass("Humanoid")
                            if hb then
                                local hp = Instance.new("TextLabel"); hp.Size = UDim2.new(1,0,0.4,0); hp.Position = UDim2.new(0,0,0.6,0); hp.BackgroundTransparency = 1; hp.Text = "HP: " .. math.floor(hb.Health); hp.TextColor3 = Color3.fromRGB(255,100,100); hp.Font = Enum.Font.Gotham; hp.TextSize = 11; hp.Parent = bb
                            end
                        end
                    end
                end
            end
        end
    end)

    task.spawn(function()
        while task.wait(0.4) do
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
                            if d < dist then closest = mob; dist = d end
                        end
                    end
                end
                if closest then
                    hrp.CFrame = CFrame.new(closest.HumanoidRootPart.Position + Vector3.new(0,0,3))
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool then local atk = tool:FindFirstChildOfClass("RemoteEvent"); if atk then pcall(function() atk:FireServer() end) end end
                end
            end
        end
    end)
end

createKeyGate(loadHub)
