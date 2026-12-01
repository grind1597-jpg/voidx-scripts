-- VoidX Hub | Blox Fruits v4
-- Key-gated, loadstring-compatible
-- Execute: loadstring(game:HttpGet("YOUR_RAW_URL"))()

local VALIDATE_URL  = "https://voidx-server-production.up.railway.app/validate"
local DEV_KEY       = "voidx-dev-2024"
-- Replace with your actual public Roblox decal/image asset ID
local ANIME_GIRL_ID = "rbxassetid://127746317980406"

-- ── Services ──────────────────────────────────────────────────────────────────
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")
local lp           = Players.LocalPlayer

if not lp then
    lp = Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    lp = Players.LocalPlayer
end

local playerGui = lp:WaitForChild("PlayerGui", 10)
if not playerGui then return end

-- ── Theme ─────────────────────────────────────────────────────────────────────
local T = {
    bg         = Color3.fromRGB(8,  6,  16),
    panel      = Color3.fromRGB(14, 10, 28),
    panelAlt   = Color3.fromRGB(18, 13, 36),
    accent1    = Color3.fromRGB(180, 60, 255),  -- vivid purple
    accent2    = Color3.fromRGB(255, 80, 180),  -- hot pink
    accent3    = Color3.fromRGB(100, 200, 255), -- ice blue
    text       = Color3.fromRGB(240, 230, 255),
    textDim    = Color3.fromRGB(140, 110, 180),
    textMuted  = Color3.fromRGB(70,  55, 100),
    togOff     = Color3.fromRGB(30,  22, 50),
    togOn      = Color3.fromRGB(160, 50, 240),
    red        = Color3.fromRGB(255, 70,  90),
    green      = Color3.fromRGB(80,  255, 160),
}

-- ── Utilities ─────────────────────────────────────────────────────────────────
local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end

local function uistroke(parent, color, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color        = color or T.accent1
    s.Thickness    = thick or 1
    s.Transparency = trans or 0.5
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function grad(parent, c0, c1, rot)
    local g = Instance.new("UIGradient")
    g.Color    = ColorSequence.new(c0, c1)
    g.Rotation = rot or 135
    g.Parent   = parent
    return g
end

local function lbl(parent, text, size, color, font, xa, ya)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text            = text
    l.TextSize        = size or 13
    l.TextColor3      = color or T.text
    l.Font            = font or Enum.Font.GothamMedium
    l.TextXAlignment  = xa or Enum.TextXAlignment.Left
    l.TextYAlignment  = ya or Enum.TextYAlignment.Center
    l.TextTruncate    = Enum.TextTruncate.AtEnd
    l.Parent          = parent
    return l
end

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

local function tween(obj, t, props)
    TweenService:Create(obj, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- ── Key Gate ──────────────────────────────────────────────────────────────────
local function createKeyGate(onSuccess)
    local old = playerGui:FindFirstChild("VoidXKeyGate")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name           = "VoidXKeyGate"
    sg.ResetOnSpawn   = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder   = 1000
    sg.IgnoreGuiInset = true
    sg.Parent         = playerGui

    -- full blur overlay
    local overlay = Instance.new("Frame")
    overlay.Size                   = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3       = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.5
    overlay.BorderSizePixel        = 0
    overlay.ZIndex                 = 1
    overlay.Parent                 = sg

    -- ambient glow behind card
    local ambGlow = Instance.new("ImageLabel")
    ambGlow.Size                   = UDim2.new(0, 700, 0, 500)
    ambGlow.Position               = UDim2.new(0.5, -350, 0.5, -250)
    ambGlow.BackgroundTransparency = 1
    ambGlow.Image                  = "rbxassetid://7912134082"
    ambGlow.ImageColor3            = Color3.fromRGB(140, 40, 255)
    ambGlow.ImageTransparency      = 0.55
    ambGlow.ZIndex                 = 1
    ambGlow.Parent                 = sg

    -- card
    local card = Instance.new("Frame")
    card.Size             = UDim2.new(0, 520, 0, 300)
    card.Position         = UDim2.new(0.5, -260, 0.5, -150)
    card.BackgroundColor3 = T.bg
    card.BorderSizePixel  = 0
    card.ZIndex           = 2
    card.Active           = true
    card.Parent           = sg
    corner(card, 18)
    uistroke(card, T.accent1, 1.5, 0.3)
    makeDraggable(card, card)

    -- subtle inner gradient
    grad(card, Color3.fromRGB(20, 10, 45), T.bg, 145)

    -- left accent strip
    local strip = Instance.new("Frame")
    strip.Size             = UDim2.new(0, 4, 1, -36)
    strip.Position         = UDim2.new(0, 0, 0, 18)
    strip.BackgroundColor3 = T.accent1
    strip.BorderSizePixel  = 0
    strip.ZIndex           = 3
    strip.Parent           = card
    corner(strip, 2)
    grad(strip, T.accent2, T.accent1, 90)

    -- anime girl panel (right side)
    local girlBg = Instance.new("Frame")
    girlBg.Size             = UDim2.new(0, 160, 1, 0)
    girlBg.Position         = UDim2.new(1, -160, 0, 0)
    girlBg.BackgroundColor3 = Color3.fromRGB(12, 6, 28)
    girlBg.BorderSizePixel  = 0
    girlBg.ZIndex           = 2
    girlBg.Parent           = card
    -- right corners only via corner + fill
    corner(girlBg, 18)
    local girlFill = Instance.new("Frame")
    girlFill.Size             = UDim2.new(0, 18, 1, 0)
    girlFill.BackgroundColor3 = Color3.fromRGB(12, 6, 28)
    girlFill.BorderSizePixel  = 0
    girlFill.ZIndex           = 2
    girlFill.Parent           = girlBg
    grad(girlBg, Color3.fromRGB(20, 8, 45), Color3.fromRGB(8, 4, 20), 180)

    local girlGlow = Instance.new("ImageLabel")
    girlGlow.Size               = UDim2.new(1, 40, 1, 40)
    girlGlow.Position           = UDim2.new(0, -20, 0, -20)
    girlGlow.BackgroundTransparency = 1
    girlGlow.Image              = "rbxassetid://7912134082"
    girlGlow.ImageColor3        = T.accent2
    girlGlow.ImageTransparency  = 0.6
    girlGlow.ZIndex             = 2
    girlGlow.Parent             = girlBg

    local girl = Instance.new("ImageLabel")
    girl.Size               = UDim2.new(1, -10, 1, -10)
    girl.Position           = UDim2.new(0, 5, 0, 5)
    girl.BackgroundTransparency = 1
    girl.Image              = ANIME_GIRL_ID
    girl.ScaleType          = Enum.ScaleType.Fit
    girl.ZIndex             = 4
    girl.Parent             = girlBg

    -- divider between left content and girl panel
    local div = Instance.new("Frame")
    div.Size             = UDim2.new(0, 1, 1, -40)
    div.Position         = UDim2.new(1, -161, 0, 20)
    div.BackgroundColor3 = T.accent1
    div.BackgroundTransparency = 0.7
    div.BorderSizePixel  = 0
    div.ZIndex           = 3
    div.Parent           = card

    -- logo
    local logoFrame = Instance.new("Frame")
    logoFrame.Size             = UDim2.new(0, 340, 0, 60)
    logoFrame.Position         = UDim2.new(0, 20, 0, 18)
    logoFrame.BackgroundTransparency = 1
    logoFrame.ZIndex           = 3
    logoFrame.Parent           = card

    local logoMain = lbl(logoFrame, "VoidX", 32, T.accent1, Enum.Font.GothamBlack)
    logoMain.Size     = UDim2.new(0, 120, 0, 38)
    logoMain.Position = UDim2.new(0, 0, 0, 0)
    logoMain.ZIndex   = 4
    -- pink shimmer on second half of logo text via UIGradient on a separate label
    local logoShimmer = lbl(logoFrame, "Hub", 22, T.accent2, Enum.Font.GothamBlack)
    logoShimmer.Size     = UDim2.new(0, 80, 0, 38)
    logoShimmer.Position = UDim2.new(0, 102, 0, 4)
    logoShimmer.ZIndex   = 4

    local tagline = lbl(logoFrame, "BLOX FRUITS  ·  PROFESSIONAL SCRIPT HUB", 9, T.textMuted, Enum.Font.GothamBold)
    tagline.Size     = UDim2.new(1, 0, 0, 14)
    tagline.Position = UDim2.new(0, 2, 0, 42)
    tagline.ZIndex   = 4
    tagline.TextTransparency = 0.2

    -- horizontal rule
    local hr = Instance.new("Frame")
    hr.Size             = UDim2.new(0, 310, 0, 1)
    hr.Position         = UDim2.new(0, 20, 0, 84)
    hr.BackgroundColor3 = T.accent1
    hr.BackgroundTransparency = 0.6
    hr.BorderSizePixel  = 0
    hr.ZIndex           = 3
    hr.Parent           = card
    grad(hr, T.accent2, T.accent1, 0)

    -- key label
    local keyLbl = lbl(card, "🔑  ACCESS KEY", 10, T.textDim, Enum.Font.GothamBold)
    keyLbl.Size     = UDim2.new(0, 300, 0, 16)
    keyLbl.Position = UDim2.new(0, 22, 0, 96)
    keyLbl.ZIndex   = 3
    keyLbl.TextTransparency = 0.1

    -- key input
    local keyBox = Instance.new("TextBox")
    keyBox.Size                 = UDim2.new(0, 300, 0, 40)
    keyBox.Position             = UDim2.new(0, 20, 0, 114)
    keyBox.BackgroundColor3     = T.panelAlt
    keyBox.TextColor3           = T.text
    keyBox.PlaceholderText      = "Enter your key..."
    keyBox.PlaceholderColor3    = T.textMuted
    keyBox.Text                 = ""
    keyBox.TextSize             = 13
    keyBox.Font                 = Enum.Font.GothamMedium
    keyBox.ClearTextOnFocus     = false
    keyBox.BorderSizePixel      = 0
    keyBox.ZIndex               = 3
    keyBox.Parent               = card
    corner(keyBox, 10)
    uistroke(keyBox, T.accent1, 1, 0.6)

    local keyPad = Instance.new("UIPadding")
    keyPad.PaddingLeft = UDim.new(0, 12)
    keyPad.Parent      = keyBox

    -- status
    local statusLbl = lbl(card, "", 11, T.red, Enum.Font.GothamMedium, Enum.TextXAlignment.Left)
    statusLbl.Size     = UDim2.new(0, 300, 0, 16)
    statusLbl.Position = UDim2.new(0, 22, 0, 158)
    statusLbl.ZIndex   = 3

    local function setStatus(msg, color)
        statusLbl.Text       = msg
        statusLbl.TextColor3 = color or T.red
    end

    -- activate button
    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(0, 300, 0, 42)
    btn.Position         = UDim2.new(0, 20, 0, 178)
    btn.BackgroundColor3 = T.accent1
    btn.TextColor3       = Color3.fromRGB(255, 255, 255)
    btn.Text             = "ACTIVATE  →"
    btn.TextSize         = 13
    btn.Font             = Enum.Font.GothamBold
    btn.BorderSizePixel  = 0
    btn.ZIndex           = 3
    btn.Parent           = card
    corner(btn, 10)
    grad(btn, T.accent2, T.accent1, 0)

    btn.MouseEnter:Connect(function() tween(btn, 0.15, {BackgroundTransparency = 0.15}) end)
    btn.MouseLeave:Connect(function() tween(btn, 0.15, {BackgroundTransparency = 0}) end)

    -- footer
    local footer = lbl(card, "discord.gg/voidx  ·  v4.0  ·  free tier", 9, T.textMuted, Enum.Font.Gotham, Enum.TextXAlignment.Left)
    footer.Size     = UDim2.new(0, 300, 0, 14)
    footer.Position = UDim2.new(0, 22, 1, -20)
    footer.ZIndex   = 3

    -- fade in
    card.BackgroundTransparency    = 1
    overlay.BackgroundTransparency = 1
    tween(card,    0.4, {BackgroundTransparency = 0})
    tween(overlay, 0.4, {BackgroundTransparency = 0.5})

    local function shake()
        local orig = card.Position
        for i = 1, 6 do
            local off = (i % 2 == 0) and 7 or -7
            tween(card, 0.04, {Position = UDim2.new(orig.X.Scale, orig.X.Offset + off, orig.Y.Scale, orig.Y.Offset)})
            task.wait(0.05)
        end
        tween(card, 0.04, {Position = orig})
    end

    local function doSuccess()
        setStatus("✓  Key accepted!", T.green)
        task.wait(0.7)
        tween(card,    0.3, {BackgroundTransparency = 1})
        tween(overlay, 0.3, {BackgroundTransparency = 1})
        task.wait(0.35)
        sg:Destroy()
        onSuccess()
    end

    btn.MouseButton1Click:Connect(function()
        local key = keyBox.Text:match("^%s*(.-)%s*$")
        if key == "" then
            setStatus("Enter a key.")
            shake()
            return
        end

        -- dev bypass
        if key == DEV_KEY then
            doSuccess()
            return
        end

        btn.Text             = "CHECKING..."
        btn.BackgroundColor3 = T.panelAlt
        setStatus("")

        local username = lp.Name
        local ok, result = pcall(function()
            return game:HttpGet(VALIDATE_URL .. "?key=" .. key .. "&user=" .. username .. "&game=bloxfruits")
        end)

        if not ok then
            setStatus("Could not reach key server.")
            btn.Text             = "ACTIVATE  →"
            btn.BackgroundColor3 = T.accent1
            shake()
            return
        end

        if result:find('"valid":true') then
            doSuccess()
        else
            local msg = "Invalid key."
            if result:find("expired")   then msg = "Key expired." end
            if result:find("wrong_user") then msg = "Key bound to another user." end
            setStatus(msg)
            btn.Text             = "ACTIVATE  →"
            btn.BackgroundColor3 = T.accent1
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
    local flyBodyPos, flyBodyGyro

    -- ── floating orb button ───────────────────────────────────────────────────
    local orb = Instance.new("TextButton")
    orb.Size             = UDim2.new(0, 54, 0, 54)
    orb.Position         = UDim2.new(0, 20, 0.5, -27)
    orb.BackgroundColor3 = T.accent1
    orb.Text             = ""
    orb.BorderSizePixel  = 0
    orb.ZIndex           = 10
    orb.Active           = true
    orb.Parent           = sg
    corner(orb, 27)
    grad(orb, T.accent2, T.accent1, 135)
    uistroke(orb, T.accent2, 2, 0.2)
    makeDraggable(orb, orb)

    -- V logo inside orb
    local orbLbl = lbl(orb, "V", 22, Color3.fromRGB(255,255,255), Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
    orbLbl.Size = UDim2.new(1, 0, 1, 0)
    orbLbl.ZIndex = 11

    -- pulsing ring
    local ring = Instance.new("Frame")
    ring.Size                   = UDim2.new(1, 12, 1, 12)
    ring.Position               = UDim2.new(0, -6, 0, -6)
    ring.BackgroundTransparency = 1
    ring.ZIndex                 = 9
    ring.Parent                 = orb
    corner(ring, 33)
    local ringS = uistroke(ring, T.accent2, 2, 0.3)

    task.spawn(function()
        while orb and orb.Parent do
            tween(ringS, 0.9, {Transparency = 0.85})
            task.wait(0.9)
            tween(ringS, 0.9, {Transparency = 0.15})
            task.wait(0.9)
        end
    end)

    -- ── main window ───────────────────────────────────────────────────────────
    local win = Instance.new("Frame")
    win.Size             = UDim2.new(0, 340, 0, 520)
    win.Position         = UDim2.new(0, 84, 0.5, -260)
    win.BackgroundColor3 = T.bg
    win.BorderSizePixel  = 0
    win.ZIndex           = 5
    win.Visible          = false
    win.Parent           = sg
    corner(win, 16)
    uistroke(win, T.accent1, 1.5, 0.35)
    makeDraggable(win, win)
    grad(win, Color3.fromRGB(18, 10, 40), T.bg, 160)

    -- ── top bar ───────────────────────────────────────────────────────────────
    local topBar = Instance.new("Frame")
    topBar.Size             = UDim2.new(1, 0, 0, 64)
    topBar.BackgroundColor3 = Color3.fromRGB(14, 8, 32)
    topBar.BorderSizePixel  = 0
    topBar.ZIndex           = 6
    topBar.Parent           = win
    corner(topBar, 16)
    grad(topBar, Color3.fromRGB(55, 15, 130), Color3.fromRGB(14, 8, 32), 90)

    -- fix bottom corners
    local topFill = Instance.new("Frame")
    topFill.Size             = UDim2.new(1, 0, 0, 16)
    topFill.Position         = UDim2.new(0, 0, 1, -16)
    topFill.BackgroundColor3 = Color3.fromRGB(14, 8, 32)
    topFill.BorderSizePixel  = 0
    topFill.ZIndex           = 6
    topFill.Parent           = topBar

    -- left accent line on top bar
    local topAccent = Instance.new("Frame")
    topAccent.Size             = UDim2.new(0, 3, 0, 36)
    topAccent.Position         = UDim2.new(0, 14, 0.5, -18)
    topAccent.BackgroundColor3 = T.accent2
    topAccent.BorderSizePixel  = 0
    topAccent.ZIndex           = 7
    topAccent.Parent           = topBar
    corner(topAccent, 2)

    local topTitle = lbl(topBar, "VoidX", 20, T.accent1, Enum.Font.GothamBlack)
    topTitle.Size     = UDim2.new(0, 80, 0, 26)
    topTitle.Position = UDim2.new(0, 24, 0, 10)
    topTitle.ZIndex   = 7

    local topSub = lbl(topBar, "Blox Fruits Hub", 10, T.accent2, Enum.Font.GothamBold)
    topSub.Size     = UDim2.new(0, 160, 0, 14)
    topSub.Position = UDim2.new(0, 25, 0, 36)
    topSub.ZIndex   = 7
    topSub.TextTransparency = 0.1

    -- anime girl small portrait in top bar
    local portrait = Instance.new("ImageLabel")
    portrait.Size               = UDim2.new(0, 46, 0, 60)
    portrait.Position           = UDim2.new(1, -100, 0, 2)
    portrait.BackgroundTransparency = 1
    portrait.Image              = ANIME_GIRL_ID
    portrait.ScaleType          = Enum.ScaleType.Fit
    portrait.ZIndex             = 8
    portrait.Parent             = topBar

    local portraitGlow = Instance.new("ImageLabel")
    portraitGlow.Size               = UDim2.new(0, 70, 0, 80)
    portraitGlow.Position           = UDim2.new(1, -112, 0, -8)
    portraitGlow.BackgroundTransparency = 1
    portraitGlow.Image              = "rbxassetid://7912134082"
    portraitGlow.ImageColor3        = T.accent2
    portraitGlow.ImageTransparency  = 0.6
    portraitGlow.ZIndex             = 7
    portraitGlow.Parent             = topBar

    -- close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size             = UDim2.new(0, 26, 0, 26)
    closeBtn.Position         = UDim2.new(1, -36, 0, 8)
    closeBtn.BackgroundColor3 = Color3.fromRGB(180, 35, 60)
    closeBtn.TextColor3       = Color3.fromRGB(255, 255, 255)
    closeBtn.Text             = "✕"
    closeBtn.TextSize         = 11
    closeBtn.Font             = Enum.Font.GothamBold
    closeBtn.BorderSizePixel  = 0
    closeBtn.ZIndex           = 9
    closeBtn.Parent           = topBar
    corner(closeBtn, 7)
    closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)

    -- bottom bar / status strip
    local btmBar = Instance.new("Frame")
    btmBar.Size             = UDim2.new(1, 0, 0, 24)
    btmBar.Position         = UDim2.new(0, 0, 1, -24)
    btmBar.BackgroundColor3 = Color3.fromRGB(10, 7, 22)
    btmBar.BorderSizePixel  = 0
    btmBar.ZIndex           = 6
    btmBar.Parent           = win
    corner(btmBar, 16)
    local btmFill = Instance.new("Frame")
    btmFill.Size             = UDim2.new(1, 0, 0, 16)
    btmFill.BackgroundColor3 = Color3.fromRGB(10, 7, 22)
    btmFill.BorderSizePixel  = 0
    btmFill.ZIndex           = 6
    btmFill.Parent           = btmBar

    local btmLbl = lbl(btmBar, "  discord.gg/voidx  ·  v4.0", 9, T.textMuted, Enum.Font.Gotham)
    btmLbl.Size   = UDim2.new(1, -60, 1, 0)
    btmLbl.ZIndex = 7

    local verDot = Instance.new("Frame")
    verDot.Size             = UDim2.new(0, 8, 0, 8)
    verDot.Position         = UDim2.new(1, -18, 0.5, -4)
    verDot.BackgroundColor3 = T.green
    verDot.BorderSizePixel  = 0
    verDot.ZIndex           = 7
    verDot.Parent           = btmBar
    corner(verDot, 4)

    -- ── scroll area ───────────────────────────────────────────────────────────
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size                   = UDim2.new(1, 0, 1, -88)
    scroll.Position               = UDim2.new(0, 0, 0, 64)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel        = 0
    scroll.ScrollBarThickness     = 3
    scroll.ScrollBarImageColor3   = T.accent1
    scroll.ScrollBarImageTransparency = 0.4
    scroll.CanvasSize             = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize    = Enum.AutomaticSize.Y
    scroll.ZIndex                 = 6
    scroll.Parent                 = win

    local list = Instance.new("UIListLayout")
    list.Padding    = UDim.new(0, 5)
    list.SortOrder  = Enum.SortOrder.LayoutOrder
    list.Parent     = scroll

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft   = UDim.new(0, 10)
    pad.PaddingRight  = UDim.new(0, 10)
    pad.PaddingTop    = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.Parent        = scroll

    local order = 0
    local function nextOrder() order += 1 return order end

    -- section header
    local function section(text, icon)
        local f = Instance.new("Frame")
        f.Size             = UDim2.new(1, 0, 0, 30)
        f.BackgroundColor3 = T.panelAlt
        f.BorderSizePixel  = 0
        f.ZIndex           = 6
        f.LayoutOrder      = nextOrder()
        f.Parent           = scroll
        corner(f, 8)
        uistroke(f, T.accent1, 1, 0.75)

        local accentLine = Instance.new("Frame")
        accentLine.Size             = UDim2.new(0, 3, 0, 18)
        accentLine.Position         = UDim2.new(0, 8, 0.5, -9)
        accentLine.BackgroundColor3 = T.accent2
        accentLine.BorderSizePixel  = 0
        accentLine.ZIndex           = 7
        accentLine.Parent           = f
        corner(accentLine, 2)

        local sLbl = lbl(f, (icon or "") .. "  " .. text:upper(), 10, T.accent1, Enum.Font.GothamBold)
        sLbl.Size     = UDim2.new(1, -20, 1, 0)
        sLbl.Position = UDim2.new(0, 18, 0, 0)
        sLbl.ZIndex   = 7
        sLbl.TextTransparency = 0.05
    end

    -- toggle row
    local function makeToggle(text, key, desc)
        local row = Instance.new("Frame")
        row.Size             = UDim2.new(1, 0, 0, 44)
        row.BackgroundColor3 = T.panel
        row.BorderSizePixel  = 0
        row.ZIndex           = 6
        row.LayoutOrder      = nextOrder()
        row.Parent           = scroll
        corner(row, 10)
        uistroke(row, T.accent1, 1, 0.85)

        -- hover bg
        row.MouseEnter:Connect(function() tween(row, 0.12, {BackgroundColor3 = T.panelAlt}) end)
        row.MouseLeave:Connect(function() tween(row, 0.12, {BackgroundColor3 = T.panel}) end)

        local nameLbl = lbl(row, text, 13, T.text, Enum.Font.GothamMedium)
        nameLbl.Size     = UDim2.new(1, -70, 0, 20)
        nameLbl.Position = UDim2.new(0, 14, 0, 6)
        nameLbl.ZIndex   = 7

        if desc then
            local descLbl = lbl(row, desc, 10, T.textMuted, Enum.Font.Gotham)
            descLbl.Size     = UDim2.new(1, -70, 0, 14)
            descLbl.Position = UDim2.new(0, 14, 0, 26)
            descLbl.ZIndex   = 7
        end

        -- toggle pill
        local pill = Instance.new("TextButton")
        pill.Size             = UDim2.new(0, 46, 0, 24)
        pill.Position         = UDim2.new(1, -56, 0.5, -12)
        pill.BackgroundColor3 = T.togOff
        pill.Text             = ""
        pill.BorderSizePixel  = 0
        pill.ZIndex           = 7
        pill.Parent           = row
        corner(pill, 12)
        uistroke(pill, T.accent1, 1, 0.7)

        local knob = Instance.new("Frame")
        knob.Size             = UDim2.new(0, 18, 0, 18)
        knob.Position         = UDim2.new(0, 3, 0.5, -9)
        knob.BackgroundColor3 = T.textMuted
        knob.BorderSizePixel  = 0
        knob.ZIndex           = 8
        knob.Parent           = pill
        corner(knob, 9)

        local function updateToggle()
            local on = states[key]
            tween(pill,  0.18, {BackgroundColor3 = on and T.togOn or T.togOff})
            tween(knob,  0.18, {
                Position         = on and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
                BackgroundColor3 = on and Color3.fromRGB(230, 200, 255) or T.textMuted
            })
        end

        pill.MouseButton1Click:Connect(function()
            states[key] = not states[key]
            updateToggle()
        end)
        -- clicking the row also toggles
        row.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                states[key] = not states[key]
                updateToggle()
            end
        end)
        updateToggle()
    end

    -- action button
    local function makeAction(text, icon, cb)
        local btn2 = Instance.new("TextButton")
        btn2.Size             = UDim2.new(1, 0, 0, 38)
        btn2.BackgroundColor3 = T.panel
        btn2.TextColor3       = T.text
        btn2.Text             = (icon and icon .. "  " or "") .. text
        btn2.TextSize         = 12
        btn2.Font             = Enum.Font.GothamMedium
        btn2.BorderSizePixel  = 0
        btn2.ZIndex           = 6
        btn2.LayoutOrder      = nextOrder()
        btn2.Parent           = scroll
        corner(btn2, 10)
        uistroke(btn2, T.accent1, 1, 0.75)

        btn2.MouseEnter:Connect(function()
            tween(btn2, 0.12, {BackgroundColor3 = T.panelAlt})
            tween(btn2, 0.12, {TextColor3 = T.accent2})
        end)
        btn2.MouseLeave:Connect(function()
            tween(btn2, 0.12, {BackgroundColor3 = T.panel})
            tween(btn2, 0.12, {TextColor3 = T.text})
        end)
        btn2.MouseButton1Click:Connect(cb)
    end

    -- ── sections ──────────────────────────────────────────────────────────────
    section("Movement", "⚡")
    makeToggle("Fly",           "fly",      "WASD + Space/Shift to control")
    makeToggle("NoClip",        "noclip",   "Walk through walls")
    makeToggle("Speed ×3",      "speed",    "48 studs/s — overrides server cap")
    makeToggle("Infinite Jump", "infJump",  "Jump repeatedly in air")

    section("Combat", "⚔")
    makeToggle("Infinite Health", "infHealth", "Max HP every frame")
    makeToggle("Player ESP",      "esp",        "Highlight all players")
    makeToggle("Auto Farm",       "autoFarm",   "TP + attack nearest mob")

    section("Teleport", "🌊")
    makeAction("Nearest Devil Fruit", "🍎", function()
        local char = lp.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local closest, best = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj.Name:find("Fruit") then
                local root = obj:FindFirstChild("Handle") or obj.PrimaryPart
                if root then
                    local d = (char.HumanoidRootPart.Position - root.Position).Magnitude
                    if d < best then closest, best = root, d end
                end
            end
        end
        if closest then
            char.HumanoidRootPart.CFrame = CFrame.new(closest.Position + Vector3.new(0, 5, 0))
        end
    end)

    makeAction("Sea Event Island", "🏝", function()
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

    makeAction("Nearest Boss", "💀", function()
        local char = lp.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local bosses = {"Gorilla_King","Saber_Expert","Yeti","Mob_Manager","Dark_Master","Wysper","Thunder_God"}
        local closest, best = nil, math.huge
        for _, obj in ipairs(workspace:GetDescendants()) do
            for _, bn in ipairs(bosses) do
                if obj.Name == bn and obj:IsA("Model") then
                    local root = obj:FindFirstChild("HumanoidRootPart")
                    if root then
                        local d = (char.HumanoidRootPart.Position - root.Position).Magnitude
                        if d < best then closest, best = root, d end
                    end
                end
            end
        end
        if closest then
            char.HumanoidRootPart.CFrame = CFrame.new(closest.Position + Vector3.new(0, 5, 0))
        end
    end)

    -- ── orb toggle ────────────────────────────────────────────────────────────
    orb.MouseButton1Click:Connect(function()
        win.Visible = not win.Visible
        if win.Visible then
            win.BackgroundTransparency = 1
            tween(win, 0.22, {BackgroundTransparency = 0})
        end
    end)

    -- ── runtime loops ─────────────────────────────────────────────────────────
    local char = lp.Character or lp.CharacterAdded:Wait()
    local hum  = char:WaitForChild("Humanoid")
    local hrp  = char:WaitForChild("HumanoidRootPart")

    lp.CharacterAdded:Connect(function(c)
        char = c
        hum  = c:WaitForChild("Humanoid")
        hrp  = c:WaitForChild("HumanoidRootPart")
        -- reset fly
        flyBodyPos, flyBodyGyro = nil, nil
    end)

    -- fly setup/teardown
    local prevFly = false
    local function setupFly()
        if flyBodyPos then flyBodyPos:Destroy() flyBodyPos = nil end
        if flyBodyGyro then flyBodyGyro:Destroy() flyBodyGyro = nil end
        if states.fly and hrp then
            flyBodyPos          = Instance.new("BodyPosition")
            flyBodyPos.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBodyPos.P        = 1e4
            flyBodyPos.Position = hrp.Position
            flyBodyPos.Parent   = hrp

            flyBodyGyro          = Instance.new("BodyGyro")
            flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            flyBodyGyro.D        = 100
            flyBodyGyro.CFrame   = hrp.CFrame
            flyBodyGyro.Parent   = hrp
        end
    end

    -- heartbeat
    RunService.Heartbeat:Connect(function()
        if not char or not hrp then return end

        -- fly state watch
        if states.fly ~= prevFly then
            prevFly = states.fly
            setupFly()
        end

        -- fly movement
        if states.fly and flyBodyPos and flyBodyGyro then
            local cam = workspace.CurrentCamera
            local mv  = Vector3.new()
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + cam.CFrame.LookVector  end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - cam.CFrame.LookVector  end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space)     then mv = mv + Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then mv = mv - Vector3.new(0, 1, 0) end
            flyBodyPos.Position = flyBodyPos.Position + mv * 1.4
            flyBodyGyro.CFrame  = cam.CFrame
        end

        -- noclip
        if states.noclip then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end

        -- speed — set every frame to fight server override
        if hum then
            hum.WalkSpeed = states.speed and 48 or 16
        end

        -- inf health
        if states.infHealth and hum then
            hum.Health = hum.MaxHealth
        end
    end)

    -- inf jump
    UIS.JumpRequest:Connect(function()
        if states.infJump and hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)

    -- ESP loop
    task.spawn(function()
        while task.wait(1.5) do
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= lp and p.Character then
                    local h = p.Character:FindFirstChild("VoidXESP")
                    if states.esp then
                        if not h then
                            local hl = Instance.new("Highlight")
                            hl.Name               = "VoidXESP"
                            hl.FillColor          = T.accent1
                            hl.OutlineColor       = T.accent2
                            hl.FillTransparency   = 0.45
                            hl.OutlineTransparency = 0
                            hl.Parent             = p.Character
                        end
                    else
                        if h then h:Destroy() end
                    end
                end
            end
        end
    end)

    -- autofarm loop — fixed: uses cdist, not dist
    task.spawn(function()
        while task.wait(0.35) do
            if not states.autoFarm then continue end
            local c   = lp.Character
            local h2  = c and c:FindFirstChild("Humanoid")
            if not c or not h2 or h2.Health <= 0 then continue end
            local hrp2 = c:FindFirstChild("HumanoidRootPart")
            if not hrp2 then continue end

            local closest, cdist = nil, math.huge
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Model") and obj ~= c then
                    local eh = obj:FindFirstChildOfClass("Humanoid")
                    if eh and eh.Health > 0 then
                        local er = obj:FindFirstChild("HumanoidRootPart")
                        if er then
                            local d = (hrp2.Position - er.Position).Magnitude
                            if d < cdist then closest, cdist = obj, d end
                        end
                    end
                end
            end

            if closest then
                local er = closest:FindFirstChild("HumanoidRootPart")
                if er then
                    if cdist > 10 then
                        hrp2.CFrame = CFrame.new(er.Position + Vector3.new(0, 3, 4))
                    end
                    -- attempt to fire tool attack
                    for _, tool in ipairs(c:GetChildren()) do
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
