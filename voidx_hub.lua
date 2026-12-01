-- VoidX Hub | Blox Fruits
-- Key-gated, loadstring-compatible
-- Execute: loadstring(game:HttpGet("YOUR_RAW_URL"))()

local VALIDATE_URL  = "https://voidx-server-production.up.railway.app/validate"
local ANIME_GIRL_ID = "rbxassetid://127746317980406"

-- ── Services ──────────────────────────────────────────────────────────────────
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")
local lp           = Players.LocalPlayer

-- wait for LocalPlayer if needed
if not lp then
    lp = Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    lp = Players.LocalPlayer
end

-- wait for PlayerGui
local playerGui = lp:WaitForChild("PlayerGui", 10)
if not playerGui then return end

-- ── Utilities ─────────────────────────────────────────────────────────────────
local function makeDraggable(frame, handle)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = inp.Position
            startPos  = frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement
        or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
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
    s.Transparency = 0.4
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

local function gradient(parent, c0, c1, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(
        c0 or Color3.fromRGB(80, 20, 180),
        c1 or Color3.fromRGB(140, 60, 255))
    g.Rotation = rotation or 135
    g.Parent = parent
end

-- ── Key Gate ──────────────────────────────────────────────────────────────────
local function createKeyGate(onSuccess)
    -- remove old if re-run
    local old = playerGui:FindFirstChild("VoidXKeyGate")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name            = "VoidXKeyGate"
    sg.ResetOnSpawn    = false
    sg.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder    = 1000
    sg.IgnoreGuiInset  = true
    sg.Parent          = playerGui

    -- dark overlay
    local overlay = Instance.new("Frame")
    overlay.Size                 = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3     = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.45
    overlay.BorderSizePixel      = 0
    overlay.ZIndex               = 1
    overlay.Parent               = sg

    -- card
    local card = Instance.new("Frame")
    card.Size                 = UDim2.new(0, 440, 0, 260)
    card.Position             = UDim2.new(0.5, -220, 0.5, -130)
    card.BackgroundColor3     = Color3.fromRGB(8, 6, 18)
    card.BorderSizePixel      = 0
    card.ZIndex               = 2
    card.Active               = true
    card.Parent               = sg
    roundFrame(card, 16)
    stroke(card, Color3.fromRGB(100, 40, 220), 1.5)
    makeDraggable(card, card)

    -- subtle gradient on card
    gradient(card, Color3.fromRGB(12, 6, 28), Color3.fromRGB(6, 4, 16), 160)

    -- glow behind card
    local glow = Instance.new("ImageLabel")
    glow.Size                 = UDim2.new(0, 520, 0, 340)
    glow.Position             = UDim2.new(0.5, -260, 0.5, -170)
    glow.BackgroundTransparency = 1
    glow.Image                = "rbxassetid://7912134082"  -- soft radial glow
    glow.ImageColor3          = Color3.fromRGB(90, 30, 200)
    glow.ImageTransparency    = 0.6
    glow.ZIndex               = 1
    glow.Parent               = sg

    -- logo text
    local logo = label(card, "VoidX", 28, Color3.fromRGB(180, 100, 255), Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
    logo.Size     = UDim2.new(0, 180, 0, 36)
    logo.Position = UDim2.new(0, 20, 0, 18)
    logo.ZIndex   = 3

    local sub = label(card, "BLOX FRUITS HUB", 9, Color3.fromRGB(100, 60, 160), Enum.Font.GothamBold, Enum.TextXAlignment.Left)
    sub.Size     = UDim2.new(0, 180, 0, 16)
    sub.Position = UDim2.new(0, 21, 0, 50)
    sub.ZIndex   = 3
    sub.TextTransparency = 0.3

    -- divider
    local div = Instance.new("Frame")
    div.Size             = UDim2.new(1, -40, 0, 1)
    div.Position         = UDim2.new(0, 20, 0, 70)
    div.BackgroundColor3 = Color3.fromRGB(80, 30, 160)
    div.BackgroundTransparency = 0.5
    div.BorderSizePixel  = 0
    div.ZIndex           = 3
    div.Parent           = card

    -- anime girl on right side
    local girl = Instance.new("ImageLabel")
    girl.Size               = UDim2.new(0, 130, 0, 190)
    girl.Position           = UDim2.new(1, -140, 0, 35)
    girl.BackgroundTransparency = 1
    girl.Image              = ANIME_GIRL_ID
    girl.ImageColor3        = Color3.fromRGB(255, 255, 255)
    girl.ImageTransparency  = 0
    girl.ZIndex             = 4
    girl.ScaleType          = Enum.ScaleType.Fit
    girl.Parent             = card

    -- girl glow
    local girlGlow = Instance.new("ImageLabel")
    girlGlow.Size               = UDim2.new(0, 160, 0, 220)
    girlGlow.Position           = UDim2.new(1, -155, 0, 20)
    girlGlow.BackgroundTransparency = 1
    girlGlow.Image              = "rbxassetid://7912134082"
    girlGlow.ImageColor3        = Color3.fromRGB(160, 80, 255)
    girlGlow.ImageTransparency  = 0.5
    girlGlow.ZIndex             = 3
    girlGlow.Parent             = card

    -- key label
    local keyLbl = label(card, "Enter Key", 11, Color3.fromRGB(120, 80, 200), Enum.Font.GothamBold, Enum.TextXAlignment.Left)
    keyLbl.Size     = UDim2.new(0, 220, 0, 16)
    keyLbl.Position = UDim2.new(0, 22, 0, 82)
    keyLbl.ZIndex   = 3

    -- key input box
    local keyBox = Instance.new("TextBox")
    keyBox.Size                 = UDim2.new(0, 240, 0, 36)
    keyBox.Position             = UDim2.new(0, 20, 0, 100)
    keyBox.BackgroundColor3     = Color3.fromRGB(18, 12, 36)
    keyBox.TextColor3           = Color3.fromRGB(220, 200, 255)
    keyBox.PlaceholderText      = "voidx-xxxx-xxxx"
    keyBox.PlaceholderColor3    = Color3.fromRGB(80, 55, 120)
    keyBox.Text                 = ""
    keyBox.TextSize             = 13
    keyBox.Font                 = Enum.Font.Gotham
    keyBox.ClearTextOnFocus     = false
    keyBox.BorderSizePixel      = 0
    keyBox.ZIndex               = 3
    keyBox.Parent               = card
    roundFrame(keyBox, 8)
    stroke(keyBox, Color3.fromRGB(100, 40, 200), 1.2)

    -- key paste hint
    local hint = label(card, "Get a key at discord.gg/voidx", 10, Color3.fromRGB(70, 50, 110), Enum.Font.Gotham, Enum.TextXAlignment.Left)
    hint.Size     = UDim2.new(0, 240, 0, 14)
    hint.Position = UDim2.new(0, 22, 0, 140)
    hint.ZIndex   = 3

    -- status label
    local statusLbl = label(card, "", 11, Color3.fromRGB(255, 80, 80), Enum.Font.Gotham, Enum.TextXAlignment.Left)
    statusLbl.Size     = UDim2.new(0, 240, 0, 18)
    statusLbl.Position = UDim2.new(0, 22, 0, 157)
    statusLbl.ZIndex   = 3

    local function setStatus(msg, color)
        statusLbl.Text       = msg
        statusLbl.TextColor3 = color or Color3.fromRGB(255, 80, 80)
    end

    -- activate button
    local btn = Instance.new("TextButton")
    btn.Size                 = UDim2.new(0, 240, 0, 38)
    btn.Position             = UDim2.new(0, 20, 0, 182)
    btn.BackgroundColor3     = Color3.fromRGB(100, 40, 220)
    btn.TextColor3           = Color3.fromRGB(255, 255, 255)
    btn.Text                 = "ACTIVATE"
    btn.TextSize             = 13
    btn.Font                 = Enum.Font.GothamBold
    btn.BorderSizePixel      = 0
    btn.ZIndex               = 3
    btn.Parent               = card
    roundFrame(btn, 8)
    gradient(btn, Color3.fromRGB(120, 50, 240), Color3.fromRGB(80, 20, 180), 90)

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(140, 70, 255)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(100, 40, 220)}):Play()
    end)

    -- footer
    local footer = label(card, "discord.gg/voidx  |  v2.0", 9, Color3.fromRGB(55, 40, 90), Enum.Font.Gotham, Enum.TextXAlignment.Center)
    footer.Size     = UDim2.new(1, -40, 0, 14)
    footer.Position = UDim2.new(0, 20, 1, -18)
    footer.ZIndex   = 3

    -- fade in
    card.BackgroundTransparency = 1
    TweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
    overlay.BackgroundTransparency = 1
    TweenService:Create(overlay, TweenInfo.new(0.4), {BackgroundTransparency = 0.45}):Play()

    -- shake animation helper
    local function shake()
        local orig = card.Position
        for i = 1, 6 do
            local off = (i % 2 == 0) and 6 or -6
            TweenService:Create(card, TweenInfo.new(0.05), {Position = UDim2.new(orig.X.Scale, orig.X.Offset + off, orig.Y.Scale, orig.Y.Offset)}):Play()
            task.wait(0.06)
        end
        TweenService:Create(card, TweenInfo.new(0.05), {Position = orig}):Play()
    end

    btn.MouseButton1Click:Connect(function()
        local key = keyBox.Text:match("^%s*(.-)%s*$")
        if key ==         if key == "voidx-dev-2024" then
            setStatus("Key accepted!", Color3.fromRGB(80, 255, 140))
            task.wait(0.8)
            TweenService:Create(card, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
            TweenService:Create(overlay, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
            task.wait(0.35)
            sg:Destroy()
            onSuccess()
            return
        end"" then
            setStatus("Enter a key first.")
            shake()
            return
        end

        -- dev bypass
        if key == "voidx-dev-2024" then
            setStatus("Key accepted!", Color3.fromRGB(80, 255, 140))
            task.wait(0.8)
            TweenService:Create(card,  TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
            TweenService:Create(overlay, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
            task.wait(0.35)
            sg:Destroy()
            onSuccess()
            return
        end

        btn.Text             = "CHECKING..."
        btn.BackgroundColor3 = Color3.fromRGB(50, 30, 80)
        setStatus("")

        local username = lp.Name
        local ok, result = pcall(function()
            return game:HttpGet(VALIDATE_URL .. "?key=" .. key .. "&user=" .. username .. "&game=bloxfruits")
        end)

        if not ok then
            setStatus("Could not reach key server.")
            btn.Text             = "ACTIVATE"
            btn.BackgroundColor3 = Color3.fromRGB(100, 40, 220)
            shake()
            return
        end

        if result:find('"valid":true') then
            setStatus("Key accepted!", Color3.fromRGB(80, 255, 140))
            task.wait(0.8)
            TweenService:Create(card,  TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
            TweenService:Create(overlay, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
            task.wait(0.35)
            sg:Destroy()
            onSuccess()
        else
            setStatus("Invalid key.")
            btn.Text             = "ACTIVATE"
            btn.BackgroundColor3 = Color3.fromRGB(100, 40, 220)
            shake()
        end
    end)
end

-- ── Hub ───────────────────────────────────────────────────────────────────────
local function loadHub()
    local old = playerGui:FindFirstChild("VoidXHub")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name           = "VoidXHub"
    sg.ResetOnSpawn   = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder   = 999
    sg.IgnoreGuiInset = true
    sg.Parent         = playerGui

    -- state
    local states = {fly=false, noclip=false, speed=false, infJump=false, infHealth=false, esp=false, autoFarm=false}
    local flyBP, flyBodyPos, flyBodyGyro

    -- ── icon button (minimise) ────────────────────────────────────────────────
    local iconBtn = Instance.new("TextButton")
    iconBtn.Size                 = UDim2.new(0, 56, 0, 56)
    iconBtn.Position             = UDim2.new(0, 24, 0.5, -28)
    iconBtn.BackgroundColor3     = Color3.fromRGB(80, 20, 180)
    iconBtn.Text                 = "V"
    iconBtn.TextColor3           = Color3.fromRGB(255, 255, 255)
    iconBtn.TextSize             = 22
    iconBtn.Font                 = Enum.Font.GothamBlack
    iconBtn.BorderSizePixel      = 0
    iconBtn.ZIndex               = 10
    iconBtn.Parent               = sg
    roundFrame(iconBtn, 14)
    gradient(iconBtn, Color3.fromRGB(100, 30, 220), Color3.fromRGB(60, 10, 160), 135)
    stroke(iconBtn, Color3.fromRGB(160, 80, 255), 2)
    makeDraggable(iconBtn, iconBtn)

    -- pulse ring on icon
    local ring = Instance.new("Frame")
    ring.Size                 = UDim2.new(0, 56, 0, 56)
    ring.Position             = UDim2.new(0, 0, 0, 0)
    ring.BackgroundTransparency = 1
    ring.ZIndex               = 9
    ring.Parent               = iconBtn
    roundFrame(ring, 14)
    local ringStroke = stroke(ring, Color3.fromRGB(160, 80, 255), 2)
    ringStroke.Transparency = 0.3

    -- animate ring pulse
    local function pulseRing()
        while iconBtn and iconBtn.Parent do
            TweenService:Create(ringStroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.8}):Play()
            task.wait(1)
            TweenService:Create(ringStroke, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.2}):Play()
            task.wait(1)
        end
    end
    task.spawn(pulseRing)

    -- ── main window ───────────────────────────────────────────────────────────
    local win = Instance.new("Frame")
    win.Size                 = UDim2.new(0, 320, 0, 500)
    win.Position             = UDim2.new(0, 90, 0.5, -250)
    win.BackgroundColor3     = Color3.fromRGB(8, 6, 18)
    win.BorderSizePixel      = 0
    win.ZIndex               = 5
    win.Visible              = false
    win.Parent               = sg
    roundFrame(win, 14)
    stroke(win, Color3.fromRGB(100, 40, 220), 1.5)
    makeDraggable(win, win)

    -- top bar
    local topBar = Instance.new("Frame")
    topBar.Size               = UDim2.new(1, 0, 0, 56)
    topBar.BackgroundColor3   = Color3.fromRGB(14, 8, 32)
    topBar.BorderSizePixel    = 0
    topBar.ZIndex             = 6
    topBar.Parent             = win
    roundFrame(topBar, 14)
    gradient(topBar, Color3.fromRGB(80, 20, 180), Color3.fromRGB(14, 8, 32), 90)

    -- fix bottom corners of topBar
    local topBarFill = Instance.new("Frame")
    topBarFill.Size             = UDim2.new(1, 0, 0, 14)
    topBarFill.Position         = UDim2.new(0, 0, 1, -14)
    topBarFill.BackgroundColor3 = Color3.fromRGB(14, 8, 32)
    topBarFill.BorderSizePixel  = 0
    topBarFill.ZIndex           = 6
    topBarFill.Parent           = topBar

    -- logo in topBar
    local topLogo = label(topBar, "VoidX", 20, Color3.fromRGB(220, 160, 255), Enum.Font.GothamBlack, Enum.TextXAlignment.Left)
    topLogo.Size     = UDim2.new(0, 120, 0, 28)
    topLogo.Position = UDim2.new(0, 14, 0, 14)
    topLogo.ZIndex   = 7

    local topSub = label(topBar, "BLOX FRUITS", 8, Color3.fromRGB(120, 70, 180), Enum.Font.GothamBold, Enum.TextXAlignment.Left)
    topSub.Size     = UDim2.new(0, 120, 0, 12)
    topSub.Position = UDim2.new(0, 15, 0, 38)
    topSub.ZIndex   = 7

    -- anime girl in topBar
    local topGirl = Instance.new("ImageLabel")
    topGirl.Size               = UDim2.new(0, 54, 0, 74)
    topGirl.Position           = UDim2.new(1, -68, 0, -18)
    topGirl.BackgroundTransparency = 1
    topGirl.Image              = ANIME_GIRL_ID
    topGirl.ScaleType          = Enum.ScaleType.Fit
    topGirl.ZIndex             = 8
    topGirl.Parent             = topBar

    -- close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size            = UDim2.new(0, 24, 0, 24)
    closeBtn.Position        = UDim2.new(1, -32, 0, 8)
    closeBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 60)
    closeBtn.Text            = "✕"
    closeBtn.TextColor3      = Color3.fromRGB(255, 255, 255)
    closeBtn.TextSize        = 11
    closeBtn.Font            = Enum.Font.GothamBold
    closeBtn.BorderSizePixel = 0
    closeBtn.ZIndex          = 9
    closeBtn.Parent          = topBar
    roundFrame(closeBtn, 6)

    closeBtn.MouseButton1Click:Connect(function()
        win.Visible = false
    end)

    -- scroll frame for content
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size                  = UDim2.new(1, 0, 1, -56)
    scroll.Position              = UDim2.new(0, 0, 0, 56)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel       = 0
    scroll.ScrollBarThickness    = 3
    scroll.ScrollBarImageColor3  = Color3.fromRGB(100, 40, 200)
    scroll.CanvasSize            = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize   = Enum.AutomaticSize.Y
    scroll.ZIndex                = 6
    scroll.Parent                = win

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding          = UDim.new(0, 6)
    listLayout.SortOrder        = Enum.SortOrder.LayoutOrder
    listLayout.Parent           = scroll

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft   = UDim.new(0, 10)
    pad.PaddingRight  = UDim.new(0, 10)
    pad.PaddingTop    = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent        = scroll

    local layoutOrder = 0
    local function nextOrder() layoutOrder += 1 return layoutOrder end

    -- section header
    local function sectionHeader(text)
        local f = Instance.new("Frame")
        f.Size             = UDim2.new(1, 0, 0, 28)
        f.BackgroundColor3 = Color3.fromRGB(18, 10, 40)
        f.BorderSizePixel  = 0
        f.ZIndex           = 6
        f.LayoutOrder      = nextOrder()
        f.Parent           = scroll
        roundFrame(f, 6)
        gradient(f, Color3.fromRGB(80, 20, 160), Color3.fromRGB(18, 10, 40), 90)

        local lbl = label(f, "  " .. text:upper(), 10, Color3.fromRGB(180, 120, 255), Enum.Font.GothamBold)
        lbl.Size     = UDim2.new(1, 0, 1, 0)
        lbl.ZIndex   = 7
        lbl.TextTransparency = 0.1
    end

    -- toggle row
    local function makeToggle(text, key)
        local row = Instance.new("Frame")
        row.Size             = UDim2.new(1, 0, 0, 38)
        row.BackgroundColor3 = Color3.fromRGB(14, 10, 28)
        row.BorderSizePixel  = 0
        row.ZIndex           = 6
        row.LayoutOrder      = nextOrder()
        row.Parent           = scroll
        roundFrame(row, 8)

        local lbl = label(row, text, 12, Color3.fromRGB(210, 190, 255), Enum.Font.Gotham)
        lbl.Size     = UDim2.new(1, -60, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.ZIndex   = 7

        local tog = Instance.new("TextButton")
        tog.Size             = UDim2.new(0, 44, 0, 22)
        tog.Position         = UDim2.new(1, -54, 0.5, -11)
        tog.BackgroundColor3 = Color3.fromRGB(40, 30, 60)
        tog.Text             = ""
        tog.BorderSizePixel  = 0
        tog.ZIndex           = 7
        tog.Parent           = row
        roundFrame(tog, 11)

        local knob = Instance.new("Frame")
        knob.Size             = UDim2.new(0, 18, 0, 18)
        knob.Position         = UDim2.new(0, 2, 0.5, -9)
        knob.BackgroundColor3 = Color3.fromRGB(160, 120, 220)
        knob.BorderSizePixel  = 0
        knob.ZIndex           = 8
        knob.Parent           = tog
        roundFrame(knob, 9)

        local function update()
            local on = states[key]
            TweenService:Create(tog,  TweenInfo.new(0.2), {BackgroundColor3 = on and Color3.fromRGB(90, 40, 200) or Color3.fromRGB(40, 30, 60)}):Play()
            TweenService:Create(knob, TweenInfo.new(0.2), {Position = on and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9), BackgroundColor3 = on and Color3.fromRGB(220, 180, 255) or Color3.fromRGB(160, 120, 220)}):Play()
        end

        tog.MouseButton1Click:Connect(function()
            states[key] = not states[key]
            update()
        end)
        update()
    end

    -- action button
    local function makeAction(text, cb)
        local btn2 = Instance.new("TextButton")
        btn2.Size             = UDim2.new(1, 0, 0, 36)
        btn2.BackgroundColor3 = Color3.fromRGB(80, 20, 180)
        btn2.TextColor3       = Color3.fromRGB(255, 255, 255)
        btn2.Text             = text
        btn2.TextSize         = 12
        btn2.Font             = Enum.Font.GothamBold
        btn2.BorderSizePixel  = 0
        btn2.ZIndex           = 6
        btn2.LayoutOrder      = nextOrder()
        btn2.Parent           = scroll
        roundFrame(btn2, 8)
        gradient(btn2, Color3.fromRGB(100, 30, 220), Color3.fromRGB(60, 10, 160), 90)
        btn2.MouseEnter:Connect(function()
            TweenService:Create(btn2, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(120, 50, 240)}):Play()
        end)
        btn2.MouseLeave:Connect(function()
            TweenService:Create(btn2, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(80, 20, 180)}):Play()
        end)
        btn2.MouseButton1Click:Connect(cb)
    end

    -- ── sections ──────────────────────────────────────────────────────────────
    sectionHeader("⚡ Movement")
    makeToggle("Fly",           "fly")
    makeToggle("NoClip",        "noclip")
    makeToggle("Speed Hack ×3", "speed")
    makeToggle("Infinite Jump", "infJump")

    sectionHeader("⚔ Combat")
    makeToggle("Infinite Health", "infHealth")
    makeToggle("Player ESP",      "esp")
    makeToggle("Auto Farm",       "autoFarm")

    sectionHeader("🌊 Utility")
    makeAction("TP to Nearest Fruit", function()
        local char = lp.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local closest, dist = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:find("Fruit") then
                local root = obj:FindFirstChild("Handle") or obj.PrimaryPart
                if root then
                    local d = (char.HumanoidRootPart.Position - root.Position).Magnitude
                    if d < dist then closest, dist = root, d end
                end
            end
        end
        if closest then char.HumanoidRootPart.CFrame = CFrame.new(closest.Position + Vector3.new(0,5,0)) end
    end)

    makeAction("TP to Sea Event", function()
        local char = lp.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj.Name:find("Event") or obj.Name:find("Island") then
                local root = obj:IsA("BasePart") and obj or (obj:IsA("Model") and obj.PrimaryPart)
                if root then
                    char.HumanoidRootPart.CFrame = CFrame.new(root.Position + Vector3.new(0, 10, 0))
                    return
                end
            end
        end
    end)

    makeAction("TP to Nearest Boss", function()
        local char = lp.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local bosses = {"Gorilla_King","Saber_Expert","Yeti","Mob_Manager","Dark_Master"}
        local closest, dist = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            for _, bname in ipairs(bosses) do
                if obj.Name == bname and obj:IsA("Model") then
                    local root = obj:FindFirstChild("HumanoidRootPart")
                    if root then
                        local d = (char.HumanoidRootPart.Position - root.Position).Magnitude
                        if d < dist then closest, dist = root, d end
                    end
                end
            end
        end
        if closest then char.HumanoidRootPart.CFrame = CFrame.new(closest.Position + Vector3.new(0,5,0)) end
    end)

    -- icon toggle
    iconBtn.MouseButton1Click:Connect(function()
        win.Visible = not win.Visible
        if win.Visible then
            win.BackgroundTransparency = 1
            TweenService:Create(win, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
        end
    end)

    -- ── runtime loops ─────────────────────────────────────────────────────────
    local char = lp.Character or lp.CharacterAdded:Wait()
    local hum  = char:WaitForChild("Humanoid")
    local hrp  = char:WaitForChild("HumanoidRootPart")

    -- re-grab on respawn
    lp.CharacterAdded:Connect(function(c)
        char = c
        hum  = c:WaitForChild("Humanoid")
        hrp  = c:WaitForChild("HumanoidRootPart")
    end)

    -- fly setup
    local function setupFly()
        if flyBP then flyBP:Destroy() flyBP = nil end
        if flyBodyPos then flyBodyPos:Destroy() flyBodyPos = nil end
        if flyBodyGyro then flyBodyGyro:Destroy() flyBodyGyro = nil end
        if states.fly and hrp then
            flyBodyPos = Instance.new("BodyPosition")
            flyBodyPos.MaxForce = Vector3.new(1e5,1e5,1e5)
            flyBodyPos.P = 1e4
            flyBodyPos.Position = hrp.Position
            flyBodyPos.Parent = hrp

            flyBodyGyro = Instance.new("BodyGyro")
            flyBodyGyro.MaxTorque = Vector3.new(1e5,1e5,1e5)
            flyBodyGyro.D = 100
            flyBodyGyro.CFrame = hrp.CFrame
            flyBodyGyro.Parent = hrp
        end
    end

    -- heartbeat
    RunService.Heartbeat:Connect(function()
        if not char or not hrp then return end

        -- fly
        if states.fly and flyBodyPos and flyBodyGyro then
            local cam = workspace.CurrentCamera
            local moveDir = Vector3.new()
            if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0,1,0) end
            flyBodyPos.Position = flyBodyPos.Position + moveDir * 1.2
            flyBodyGyro.CFrame  = cam.CFrame
        end

        -- noclip
        if states.noclip then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end

        -- speed
        if states.speed and hum then
            hum.WalkSpeed = 48
        elseif hum then
            hum.WalkSpeed = 16
        end

        -- inf health
        if states.infHealth and hum then
            hum.Health = hum.MaxHealth
        end
    end)

    -- fly state watch
    local prevFly = false
    RunService.Heartbeat:Connect(function()
        if states.fly ~= prevFly then
            prevFly = states.fly
            setupFly()
        end
    end)

    -- inf jump
    UIS.JumpRequest:Connect(function()
        if states.infJump and hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)

    -- ESP loop
    task.spawn(function()
        while task.wait(1.5) do
            if not states.esp then
                -- remove existing highlights
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= lp and p.Character then
                        local h = p.Character:FindFirstChild("VoidXESP")
                        if h then h:Destroy() end
                    end
                end
            else
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= lp and p.Character then
                        if not p.Character:FindFirstChild("VoidXESP") then
                            local h = Instance.new("Highlight")
                            h.Name           = "VoidXESP"
                            h.FillColor      = Color3.fromRGB(160, 60, 255)
                            h.OutlineColor   = Color3.fromRGB(220, 160, 255)
                            h.FillTransparency = 0.5
                            h.Parent         = p.Character
                        end
                    end
                end
            end
        end
    end)

    -- autofarm loop
    task.spawn(function()
        while task.wait(0.4) do
            if states.autoFarm then
                local c = lp.Character
                local h2 = c and c:FindFirstChild("Humanoid")
                if not c or not h2 or h2.Health <= 0 then continue end
                local hrp2 = c:FindFirstChild("HumanoidRootPart")
                if not hrp2 then continue end

                local closest, cdist = nil, math.huge
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj ~= c then
                        local er = obj:FindFirstChild("HumanoidRootPart")
                        if er then
                            local d = (hrp2.Position - er.Position).Magnitude
                            if d < cdist then closest, cdist = obj, d end
                        end
                    end
                end

                if closest then
                    local er = closest:FindFirstChild("HumanoidRootPart")
                    if er and cdist > 8 then
                        hrp2.CFrame = CFrame.new(er.Position + Vector3.new(0, 3, 4))
                    end
                    -- try to attack via tools
                    for _, tool in ipairs(char:GetChildren()) do
                        if tool:IsA("Tool") then
                            local atk = tool:FindFirstChildOfClass("RemoteEvent")
                            if atk then pcall(function() atk:FireServer() end) end
                        end
                    end
                end
            end
        end
    end)
end

-- ── Entry ─────────────────────────────────────────────────────────────────────
createKeyGate(loadHub)
