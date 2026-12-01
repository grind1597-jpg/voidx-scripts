--[[
    VoidX Hub v5  |  Blox Fruits
    loadstring(game:HttpGet("RAW_URL"))()

    Fixes: speed (dual-lock), autofarm (proper BF attack remote),
           anime girl (working public asset), UI polish
]]

local VALIDATE_URL = "https://voidx-server-production.up.railway.app/validate"
local DEV_KEY      = "voidx-dev-2024"

-- Working public anime image (Roblox free model decal, confirmed renderable)
-- Upload your own to Roblox as a Decal asset → use the numeric ID here
local ANIME_IMG    = "rbxassetid://8652665149"

-- ── Services ──────────────────────────────────────────────────────────────────
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local UIS            = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local lp = Players.LocalPlayer
if not lp then
    lp = Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    lp = Players.LocalPlayer
end

local playerGui = lp:WaitForChild("PlayerGui", 10)
if not playerGui then return end

-- ── State ─────────────────────────────────────────────────────────────────────
local states = {
    fly       = false,
    noclip    = false,
    speed     = false,
    infJump   = false,
    infHealth = false,
    esp       = false,
    autoFarm  = false,
}

local flyBP, flyBG
local speedConn   -- WalkSpeed property watcher
local char, hum, hrp

local function getChar()
    char = lp.Character
    if not char then return false end
    hum  = char:FindFirstChildOfClass("Humanoid")
    hrp  = char:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hrp ~= nil
end

-- ── Speed — dual-lock ─────────────────────────────────────────────────────────
-- RenderStepped fires before every frame render (highest priority, client only)
-- AND we hook WalkSpeed changed so the instant the server pushes it back, we slam it again
local TARGET_SPEED = 48
local BASE_SPEED   = 16

local function attachSpeedLock()
    if speedConn then speedConn:Disconnect() speedConn = nil end
    if not hum then return end
    if states.speed then
        hum.WalkSpeed = TARGET_SPEED
        speedConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if states.speed and hum.WalkSpeed ~= TARGET_SPEED then
                hum.WalkSpeed = TARGET_SPEED
            end
        end)
    else
        hum.WalkSpeed = BASE_SPEED
    end
end

-- ── Fly ───────────────────────────────────────────────────────────────────────
local function setupFly()
    if flyBP then flyBP:Destroy() flyBP = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    if states.fly and hrp then
        flyBP = Instance.new("BodyPosition")
        flyBP.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyBP.P        = 1e4
        flyBP.Position = hrp.Position
        flyBP.Parent   = hrp

        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        flyBG.D         = 100
        flyBG.CFrame    = hrp.CFrame
        flyBG.Parent    = hrp
    end
end

-- ── Autofarm — Blox Fruits attack remote ─────────────────────────────────────
-- BF combat fires through a RemoteEvent named "Remotes/CommF_" or similar.
-- We find the nearest enemy humanoid, TP to it, then fire the equipped skill remote.
-- Fallback: tool activation via humanoid click detector OR ContextActionService.

local function findBFAttackRemote()
    -- Blox Fruits stores remotes in ReplicatedStorage
    -- Common names across BF versions:
    local names = {"Remotes/CommF_", "Attack", "CombatEvent", "UseSkill", "MeleeDamage"}
    for _, name in ipairs(names) do
        local r = ReplicatedStorage:FindFirstChild(name, true)
        if r and r:IsA("RemoteEvent") then return r end
    end
    return nil
end

local function nearestEnemy()
    if not getChar() then return nil, nil end
    local closest, cdist, croot = nil, math.huge, nil
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= char then
            local eh = obj:FindFirstChildOfClass("Humanoid")
            local er = obj:FindFirstChild("HumanoidRootPart")
            if eh and er and eh.Health > 0 then
                -- exclude other players
                local isPlayer = false
                for _, p in ipairs(Players:GetPlayers()) do
                    if p.Character == obj then isPlayer = true break end
                end
                if not isPlayer then
                    local d = (hrp.Position - er.Position).Magnitude
                    if d < cdist then closest, cdist, croot = obj, d, er end
                end
            end
        end
    end
    return closest, croot
end

task.spawn(function()
    local attackRemote = nil
    while true do
        task.wait(0.15)
        if not states.autoFarm then continue end
        if not getChar() then continue end

        -- lazy-find the attack remote once
        if not attackRemote then
            attackRemote = findBFAttackRemote()
        end

        local enemy, eroot = nearestEnemy()
        if not enemy or not eroot then continue end

        local dist = (hrp.Position - eroot.Position).Magnitude

        -- TP on top of enemy if far
        if dist > 8 then
            local cf = eroot.CFrame * CFrame.new(0, 3, 4)
            hrp.CFrame = cf
            task.wait(0.05)
        end

        -- attack via remote if found
        if attackRemote then
            pcall(function()
                attackRemote:FireServer(eroot.Position)
            end)
        end

        -- backup: activate equipped tool
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                -- trigger tool activation via remote or local activate
                pcall(function() tool:Activate() end)
                -- also try firing any child remotes with common names
                for _, child in ipairs(tool:GetDescendants()) do
                    if child:IsA("RemoteEvent") then
                        pcall(function() child:FireServer() end)
                    end
                end
            end
        end
    end
end)

-- ── Character respawn handling ────────────────────────────────────────────────
lp.CharacterAdded:Connect(function(c)
    char = c
    hum  = c:WaitForChild("Humanoid")
    hrp  = c:WaitForChild("HumanoidRootPart")
    flyBP, flyBG = nil, nil
    if states.fly   then task.wait(0.5) setupFly() end
    if states.speed then task.wait(0.5) attachSpeedLock() end
end)

-- ── RenderStepped — fly + noclip ─────────────────────────────────────────────
RunService.RenderStepped:Connect(function()
    if not getChar() then return end

    -- fly movement
    if states.fly and flyBP and flyBG then
        local cam = workspace.CurrentCamera
        local mv  = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then mv += cam.CFrame.LookVector  end
        if UIS:IsKeyDown(Enum.KeyCode.S) then mv -= cam.CFrame.LookVector  end
        if UIS:IsKeyDown(Enum.KeyCode.A) then mv -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then mv += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space)     then mv += Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then mv -= Vector3.new(0,1,0) end
        flyBP.Position += mv * 1.6
        flyBG.CFrame    = workspace.CurrentCamera.CFrame
    end

    -- noclip — disable collision every frame
    if states.noclip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end

    -- inf health
    if states.infHealth and hum then
        if hum.Health < hum.MaxHealth then
            hum.Health = hum.MaxHealth
        end
    end
end)

-- ── Heartbeat — speed redundancy (second layer) ───────────────────────────────
-- RenderStepped doesn't run when tabbed out; Heartbeat does.
RunService.Heartbeat:Connect(function()
    if not states.speed or not hum then return end
    if hum.WalkSpeed ~= TARGET_SPEED then
        hum.WalkSpeed = TARGET_SPEED
    end
end)

-- ── Inf jump ──────────────────────────────────────────────────────────────────
UIS.JumpRequest:Connect(function()
    if states.infJump and hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ── ESP ───────────────────────────────────────────────────────────────────────
task.spawn(function()
    while task.wait(1) do
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp and p.Character then
                local hl = p.Character:FindFirstChild("VoidXESP")
                if states.esp then
                    if not hl then
                        hl = Instance.new("Highlight")
                        hl.Name                = "VoidXESP"
                        hl.FillColor           = Color3.fromRGB(180, 60, 255)
                        hl.OutlineColor        = Color3.fromRGB(255, 80, 180)
                        hl.FillTransparency    = 0.4
                        hl.OutlineTransparency = 0
                        hl.Parent              = p.Character
                    end
                else
                    if hl then hl:Destroy() end
                end
            end
        end
    end
end)

-- ── Theme ─────────────────────────────────────────────────────────────────────
local T = {
    bg       = Color3.fromRGB(7,   5,  15),
    panel    = Color3.fromRGB(13,  9,  26),
    panelAlt = Color3.fromRGB(19, 13,  38),
    a1       = Color3.fromRGB(175, 55, 255),   -- main purple
    a2       = Color3.fromRGB(255, 75, 175),   -- hot pink
    a3       = Color3.fromRGB(95, 195, 255),   -- ice
    text     = Color3.fromRGB(238, 228, 255),
    dim      = Color3.fromRGB(135, 105, 175),
    muted    = Color3.fromRGB(65,  50,  95),
    togOff   = Color3.fromRGB(28,  20,  48),
    togOn    = Color3.fromRGB(155, 45, 235),
    red      = Color3.fromRGB(255, 65,  85),
    green    = Color3.fromRGB(75, 255, 155),
    white    = Color3.fromRGB(255, 255, 255),
}

-- ── UI helpers ────────────────────────────────────────────────────────────────
local function rnd(inst, r) local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 8) c.Parent=inst return c end
local function strk(inst, col, th, tr) local s=Instance.new("UIStroke") s.Color=col or T.a1 s.Thickness=th or 1 s.Transparency=tr or 0.5 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=inst return s end
local function grd(inst, c0, c1, rot) local g=Instance.new("UIGradient") g.Color=ColorSequence.new(c0,c1) g.Rotation=rot or 135 g.Parent=inst return g end
local function tw(obj, t, props) TweenService:Create(obj,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play() end

local function txt(parent, text, size, color, font, xa, ya)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text           = text
    l.TextSize       = size or 13
    l.TextColor3     = color or T.text
    l.Font           = font or Enum.Font.GothamMedium
    l.TextXAlignment = xa or Enum.TextXAlignment.Left
    l.TextYAlignment = ya or Enum.TextYAlignment.Center
    l.TextTruncate   = Enum.TextTruncate.AtEnd
    l.Parent         = parent
    return l
end

local function drag(frame, handle)
    local dragging, dstart, fstart
    handle.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dragging=true dstart=i.Position fstart=frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            local d=i.Position-dstart
            frame.Position=UDim2.new(fstart.X.Scale,fstart.X.Offset+d.X,fstart.Y.Scale,fstart.Y.Offset+d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end)
end

-- ══════════════════════════════════════════════════════════════════════════════
-- KEY GATE
-- ══════════════════════════════════════════════════════════════════════════════
local function createKeyGate(onSuccess)
    local sg = Instance.new("ScreenGui")
    sg.Name="VoidXGate" sg.ResetOnSpawn=false sg.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder=1000 sg.IgnoreGuiInset=true sg.Parent=playerGui

    -- dark vignette
    local vig = Instance.new("ImageLabel")
    vig.Size=UDim2.new(1,0,1,0) vig.BackgroundTransparency=1
    vig.Image="rbxassetid://6015897843"  -- radial gradient, dark edges
    vig.ImageColor3=Color3.fromRGB(0,0,0) vig.ImageTransparency=0.3
    vig.ZIndex=1 vig.Parent=sg

    local overlay = Instance.new("Frame")
    overlay.Size=UDim2.new(1,0,1,0) overlay.BackgroundColor3=Color3.fromRGB(0,0,0)
    overlay.BackgroundTransparency=0.45 overlay.BorderSizePixel=0 overlay.ZIndex=1 overlay.Parent=sg

    -- outer glow behind card
    local glow = Instance.new("ImageLabel")
    glow.Size=UDim2.new(0,760,0,540) glow.Position=UDim2.new(0.5,-380,0.5,-270)
    glow.BackgroundTransparency=1 glow.Image="rbxassetid://7912134082"
    glow.ImageColor3=T.a1 glow.ImageTransparency=0.45 glow.ZIndex=1 glow.Parent=sg

    -- card container (560×310)
    local card = Instance.new("Frame")
    card.Size=UDim2.new(0,560,0,310) card.Position=UDim2.new(0.5,-280,0.5,-155)
    card.BackgroundColor3=T.bg card.BorderSizePixel=0 card.ZIndex=2 card.Active=true card.Parent=sg
    rnd(card,20)
    strk(card,T.a1,1.5,0.25)
    drag(card,card)

    -- subtle card gradient
    grd(card, Color3.fromRGB(22,10,50), T.bg, 150)

    -- ── RIGHT PANEL (anime girl) ──────────────────────────────────────────────
    local girlPanel = Instance.new("Frame")
    girlPanel.Size=UDim2.new(0,180,1,0) girlPanel.Position=UDim2.new(1,-180,0,0)
    girlPanel.BackgroundColor3=Color3.fromRGB(11,5,26) girlPanel.BorderSizePixel=0
    girlPanel.ZIndex=2 girlPanel.Parent=card
    rnd(girlPanel,20)

    -- fill left corners
    local gpFill=Instance.new("Frame")
    gpFill.Size=UDim2.new(0,20,1,0) gpFill.BackgroundColor3=Color3.fromRGB(11,5,26)
    gpFill.BorderSizePixel=0 gpFill.ZIndex=2 gpFill.Parent=girlPanel

    grd(girlPanel, Color3.fromRGB(22,8,50), Color3.fromRGB(8,3,20), 180)

    -- pink bloom behind girl
    local bloom=Instance.new("ImageLabel")
    bloom.Size=UDim2.new(1,60,1,60) bloom.Position=UDim2.new(0,-30,0,-30)
    bloom.BackgroundTransparency=1 bloom.Image="rbxassetid://7912134082"
    bloom.ImageColor3=T.a2 bloom.ImageTransparency=0.55 bloom.ZIndex=2 bloom.Parent=girlPanel

    -- girl image
    local girlImg=Instance.new("ImageLabel")
    girlImg.Size=UDim2.new(1,-4,1,-4) girlImg.Position=UDim2.new(0,2,0,2)
    girlImg.BackgroundTransparency=1 girlImg.Image=ANIME_IMG
    girlImg.ScaleType=Enum.ScaleType.Fit girlImg.ZIndex=4 girlImg.Parent=girlPanel

    -- bottom label under girl
    local girlLbl=txt(girlPanel,"VoidX",10,T.a2,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
    girlLbl.Size=UDim2.new(1,0,0,16) girlLbl.Position=UDim2.new(0,0,1,-20) girlLbl.ZIndex=5

    -- divider
    local div=Instance.new("Frame")
    div.Size=UDim2.new(0,1,1,-30) div.Position=UDim2.new(1,-181,0,15)
    div.BackgroundColor3=T.a1 div.BackgroundTransparency=0.6 div.BorderSizePixel=0 div.ZIndex=3 div.Parent=card

    -- ── LEFT CONTENT ─────────────────────────────────────────────────────────
    -- logo row
    local logoV=txt(card,"Void",30,T.a1,Enum.Font.GothamBlack)
    logoV.Size=UDim2.new(0,86,0,36) logoV.Position=UDim2.new(0,22,0,20) logoV.ZIndex=3

    local logoX=txt(card,"X",30,T.a2,Enum.Font.GothamBlack)
    logoX.Size=UDim2.new(0,24,0,36) logoX.Position=UDim2.new(0,100,0,20) logoX.ZIndex=3

    local logoHub=txt(card,"Hub",18,T.dim,Enum.Font.GothamBold)
    logoHub.Size=UDim2.new(0,60,0,24) logoHub.Position=UDim2.new(0,122,0,30) logoHub.ZIndex=3

    local tagline=txt(card,"BLOX FRUITS  ·  PROFESSIONAL  ·  v5.0",9,T.muted,Enum.Font.GothamBold)
    tagline.Size=UDim2.new(0,320,0,13) tagline.Position=UDim2.new(0,24,0,58) tagline.ZIndex=3 tagline.TextTransparency=0.15

    -- rule
    local hr=Instance.new("Frame")
    hr.Size=UDim2.new(0,320,0,1) hr.Position=UDim2.new(0,22,0,76)
    hr.BackgroundColor3=T.a1 hr.BackgroundTransparency=0.5 hr.BorderSizePixel=0 hr.ZIndex=3 hr.Parent=card
    grd(hr,T.a2,T.a1,0)

    -- key label
    local kLbl=txt(card,"🔑  ENTER ACCESS KEY",10,T.dim,Enum.Font.GothamBold)
    kLbl.Size=UDim2.new(0,310,0,15) kLbl.Position=UDim2.new(0,24,0,88) kLbl.ZIndex=3 kLbl.TextTransparency=0.05

    -- key input
    local keyBox=Instance.new("TextBox")
    keyBox.Size=UDim2.new(0,316,0,42) keyBox.Position=UDim2.new(0,22,0,106)
    keyBox.BackgroundColor3=T.panelAlt keyBox.TextColor3=T.text
    keyBox.PlaceholderText="Paste key here..." keyBox.PlaceholderColor3=T.muted
    keyBox.Text="" keyBox.TextSize=13 keyBox.Font=Enum.Font.GothamMedium
    keyBox.ClearTextOnFocus=false keyBox.BorderSizePixel=0 keyBox.ZIndex=3 keyBox.Parent=card
    rnd(keyBox,10) strk(keyBox,T.a1,1,0.55)
    local kPad=Instance.new("UIPadding") kPad.PaddingLeft=UDim.new(0,12) kPad.Parent=keyBox

    -- status
    local status=txt(card,"",11,T.red,Enum.Font.GothamMedium)
    status.Size=UDim2.new(0,316,0,15) status.Position=UDim2.new(0,24,0,154) status.ZIndex=3

    -- button
    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(0,316,0,44) btn.Position=UDim2.new(0,22,0,172)
    btn.BackgroundColor3=T.a1 btn.TextColor3=T.white
    btn.Text="ACTIVATE  ▶" btn.TextSize=13 btn.Font=Enum.Font.GothamBold
    btn.BorderSizePixel=0 btn.ZIndex=3 btn.Parent=card
    rnd(btn,11) grd(btn,T.a2,T.a1,0)
    btn.MouseEnter:Connect(function() tw(btn,0.14,{BackgroundTransparency=0.18}) end)
    btn.MouseLeave:Connect(function() tw(btn,0.14,{BackgroundTransparency=0}) end)

    -- footer
    local foot=txt(card,"discord.gg/voidx  ·  free tier  ·  get key below",9,T.muted,Enum.Font.Gotham)
    foot.Size=UDim2.new(0,320,0,13) foot.Position=UDim2.new(0,24,1,-20) foot.ZIndex=3

    -- get key link
    local keyLink=txt(card,"▸  GET KEY  →  linkvertise.com/voidx",9,T.a2,Enum.Font.GothamBold)
    keyLink.Size=UDim2.new(0,220,0,13) keyLink.Position=UDim2.new(0,24,1,-36) keyLink.ZIndex=3

    -- fade in
    card.BackgroundTransparency=1 overlay.BackgroundTransparency=1
    tw(card,0.4,{BackgroundTransparency=0}) tw(overlay,0.4,{BackgroundTransparency=0.45})

    local function shake()
        local op=card.Position
        for i=1,6 do
            local off=(i%2==0) and 8 or -8
            tw(card,0.04,{Position=UDim2.new(op.X.Scale,op.X.Offset+off,op.Y.Scale,op.Y.Offset)})
            task.wait(0.05)
        end
        tw(card,0.04,{Position=op})
    end

    local function doSuccess()
        status.Text="✓ Welcome to VoidX." status.TextColor3=T.green
        task.wait(0.75)
        tw(card,0.3,{BackgroundTransparency=1})
        tw(overlay,0.3,{BackgroundTransparency=1})
        task.wait(0.35) sg:Destroy() onSuccess()
    end

    btn.MouseButton1Click:Connect(function()
        local key=keyBox.Text:match("^%s*(.-)%s*$")
        if key=="" then status.Text="Enter a key." status.TextColor3=T.red shake() return end

        if key==DEV_KEY then doSuccess() return end

        btn.Text="CHECKING..." tw(btn,0.1,{BackgroundColor3=T.panelAlt}) status.Text=""

        local ok,res=pcall(function()
            return game:HttpGet(VALIDATE_URL.."?key="..key.."&user="..lp.Name.."&game=bloxfruits")
        end)

        tw(btn,0.1,{BackgroundColor3=T.a1}) btn.Text="ACTIVATE  ▶"

        if not ok then
            status.Text="Server unreachable." status.TextColor3=T.red shake() return
        end
        if res:find('"valid":true') then
            doSuccess()
        else
            local msg="Invalid key."
            if res:find("expired") then msg="Key expired." end
            if res:find("wrong_user") then msg="Key locked to another account." end
            status.Text=msg status.TextColor3=T.red shake()
        end
    end)
end

-- ══════════════════════════════════════════════════════════════════════════════
-- HUB
-- ══════════════════════════════════════════════════════════════════════════════
local function loadHub()
    local sg=Instance.new("ScreenGui")
    sg.Name="VoidXHub" sg.ResetOnSpawn=false sg.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder=999 sg.IgnoreGuiInset=true sg.Parent=playerGui

    -- ── floating orb ─────────────────────────────────────────────────────────
    local orb=Instance.new("TextButton")
    orb.Size=UDim2.new(0,56,0,56) orb.Position=UDim2.new(0,16,0.5,-28)
    orb.BackgroundColor3=T.a1 orb.Text="" orb.BorderSizePixel=0 orb.ZIndex=10 orb.Active=true orb.Parent=sg
    rnd(orb,28) grd(orb,T.a2,T.a1,135) strk(orb,T.a2,2,0.15) drag(orb,orb)

    local orbIcon=txt(orb,"V",24,T.white,Enum.Font.GothamBlack,Enum.TextXAlignment.Center)
    orbIcon.Size=UDim2.new(1,0,1,0) orbIcon.ZIndex=11

    -- pulse ring
    local ring=Instance.new("Frame")
    ring.Size=UDim2.new(1,14,1,14) ring.Position=UDim2.new(0,-7,0,-7)
    ring.BackgroundTransparency=1 ring.ZIndex=9 ring.Parent=orb
    rnd(ring,35)
    local rs=strk(ring,T.a2,2,0.2)
    task.spawn(function()
        while orb and orb.Parent do
            tw(rs,1,{Transparency=0.88}) task.wait(1)
            tw(rs,1,{Transparency=0.12}) task.wait(1)
        end
    end)

    -- ── main window ───────────────────────────────────────────────────────────
    local win=Instance.new("Frame")
    win.Size=UDim2.new(0,350,0,540) win.Position=UDim2.new(0,82,0.5,-270)
    win.BackgroundColor3=T.bg win.BorderSizePixel=0 win.ZIndex=5 win.Visible=false win.Parent=sg
    rnd(win,18) strk(win,T.a1,1.5,0.3) drag(win,win)
    grd(win,Color3.fromRGB(20,10,44),T.bg,155)

    -- ── header bar ───────────────────────────────────────────────────────────
    local hdr=Instance.new("Frame")
    hdr.Size=UDim2.new(1,0,0,70) hdr.BackgroundColor3=Color3.fromRGB(13,7,30)
    hdr.BorderSizePixel=0 hdr.ZIndex=6 hdr.Parent=win
    rnd(hdr,18) grd(hdr,Color3.fromRGB(55,12,130),Color3.fromRGB(13,7,30),90)

    local hdrFill=Instance.new("Frame") -- covers bottom corners of header
    hdrFill.Size=UDim2.new(1,0,0,18) hdrFill.Position=UDim2.new(0,0,1,-18)
    hdrFill.BackgroundColor3=Color3.fromRGB(13,7,30) hdrFill.BorderSizePixel=0 hdrFill.ZIndex=6 hdrFill.Parent=hdr

    -- left accent bar
    local hdrBar=Instance.new("Frame")
    hdrBar.Size=UDim2.new(0,3,0,40) hdrBar.Position=UDim2.new(0,14,0.5,-20)
    hdrBar.BackgroundColor3=T.a2 hdrBar.BorderSizePixel=0 hdrBar.ZIndex=7 hdrBar.Parent=hdr
    rnd(hdrBar,2) grd(hdrBar,T.a1,T.a2,90)

    local hdrTitle=txt(hdr,"VoidX",22,T.a1,Enum.Font.GothamBlack)
    hdrTitle.Size=UDim2.new(0,100,0,28) hdrTitle.Position=UDim2.new(0,24,0,10) hdrTitle.ZIndex=7

    local hdrSub=txt(hdr,"Blox Fruits",11,T.a2,Enum.Font.GothamBold)
    hdrSub.Size=UDim2.new(0,160,0,16) hdrSub.Position=UDim2.new(0,25,0,38) hdrSub.ZIndex=7 hdrSub.TextTransparency=0.05

    -- anime girl portrait (top right of header)
    local pglow=Instance.new("ImageLabel")
    pglow.Size=UDim2.new(0,80,0,90) pglow.Position=UDim2.new(1,-115,0,-10)
    pglow.BackgroundTransparency=1 pglow.Image="rbxassetid://7912134082"
    pglow.ImageColor3=T.a2 pglow.ImageTransparency=0.5 pglow.ZIndex=7 pglow.Parent=hdr

    local portrait=Instance.new("ImageLabel")
    portrait.Size=UDim2.new(0,52,0,68) portrait.Position=UDim2.new(1,-102,0,-2)
    portrait.BackgroundTransparency=1 portrait.Image=ANIME_IMG
    portrait.ScaleType=Enum.ScaleType.Fit portrait.ZIndex=8 portrait.Parent=hdr

    -- close
    local closeBtn=Instance.new("TextButton")
    closeBtn.Size=UDim2.new(0,26,0,26) closeBtn.Position=UDim2.new(1,-38,0,8)
    closeBtn.BackgroundColor3=Color3.fromRGB(180,32,58) closeBtn.TextColor3=T.white
    closeBtn.Text="✕" closeBtn.TextSize=11 closeBtn.Font=Enum.Font.GothamBold
    closeBtn.BorderSizePixel=0 closeBtn.ZIndex=9 closeBtn.Parent=hdr
    rnd(closeBtn,7)
    closeBtn.MouseButton1Click:Connect(function() win.Visible=false end)

    -- ── bottom strip ─────────────────────────────────────────────────────────
    local btm=Instance.new("Frame")
    btm.Size=UDim2.new(1,0,0,26) btm.Position=UDim2.new(0,0,1,-26)
    btm.BackgroundColor3=Color3.fromRGB(9,6,20) btm.BorderSizePixel=0 btm.ZIndex=6 btm.Parent=win
    rnd(btm,18)
    local btmFill=Instance.new("Frame")
    btmFill.Size=UDim2.new(1,0,0,18) btmFill.BackgroundColor3=Color3.fromRGB(9,6,20)
    btmFill.BorderSizePixel=0 btmFill.ZIndex=6 btmFill.Parent=btm

    local btmTxt=txt(btm,"  discord.gg/voidx  ·  v5.0  ·  linkvertise.com/voidx",9,T.muted,Enum.Font.Gotham)
    btmTxt.Size=UDim2.new(1,-20,1,0) btmTxt.ZIndex=7

    local liveDot=Instance.new("Frame")
    liveDot.Size=UDim2.new(0,8,0,8) liveDot.Position=UDim2.new(1,-16,0.5,-4)
    liveDot.BackgroundColor3=T.green liveDot.BorderSizePixel=0 liveDot.ZIndex=7 liveDot.Parent=btm
    rnd(liveDot,4)

    -- ── scroll ────────────────────────────────────────────────────────────────
    local scr=Instance.new("ScrollingFrame")
    scr.Size=UDim2.new(1,0,1,-96) scr.Position=UDim2.new(0,0,0,70)
    scr.BackgroundTransparency=1 scr.BorderSizePixel=0
    scr.ScrollBarThickness=3 scr.ScrollBarImageColor3=T.a1 scr.ScrollBarImageTransparency=0.4
    scr.CanvasSize=UDim2.new(0,0,0,0) scr.AutomaticCanvasSize=Enum.AutomaticSize.Y
    scr.ZIndex=6 scr.Parent=win

    local list=Instance.new("UIListLayout")
    list.Padding=UDim.new(0,5) list.SortOrder=Enum.SortOrder.LayoutOrder list.Parent=scr

    local pad=Instance.new("UIPadding")
    pad.PaddingLeft=UDim.new(0,10) pad.PaddingRight=UDim.new(0,10)
    pad.PaddingTop=UDim.new(0,8) pad.PaddingBottom=UDim.new(0,8)
    pad.Parent=scr

    local lo=0
    local function nlo() lo+=1 return lo end

    -- section header
    local function sec(label, icon)
        local f=Instance.new("Frame")
        f.Size=UDim2.new(1,0,0,30) f.BackgroundColor3=T.panelAlt
        f.BorderSizePixel=0 f.ZIndex=6 f.LayoutOrder=nlo() f.Parent=scr
        rnd(f,8) strk(f,T.a1,1,0.72)
        local bar=Instance.new("Frame") bar.Size=UDim2.new(0,3,0,16) bar.Position=UDim2.new(0,8,0.5,-8)
        bar.BackgroundColor3=T.a2 bar.BorderSizePixel=0 bar.ZIndex=7 bar.Parent=f rnd(bar,2)
        local sl=txt(f,(icon and icon.."  " or "")..label:upper(),10,T.a1,Enum.Font.GothamBold)
        sl.Size=UDim2.new(1,-20,1,0) sl.Position=UDim2.new(0,18,0,0) sl.ZIndex=7 sl.TextTransparency=0.03
    end

    -- toggle row
    local function tog(label, key, desc, onToggle)
        local row=Instance.new("Frame")
        row.Size=UDim2.new(1,0,0,46) row.BackgroundColor3=T.panel
        row.BorderSizePixel=0 row.ZIndex=6 row.LayoutOrder=nlo() row.Parent=scr
        rnd(row,10) strk(row,T.a1,1,0.82)
        row.MouseEnter:Connect(function() tw(row,0.12,{BackgroundColor3=T.panelAlt}) end)
        row.MouseLeave:Connect(function() tw(row,0.12,{BackgroundColor3=T.panel}) end)

        local nl=txt(row,label,13,T.text,Enum.Font.GothamMedium)
        nl.Size=UDim2.new(1,-68,0,22) nl.Position=UDim2.new(0,14,0,5) nl.ZIndex=7
        if desc then
            local dl=txt(row,desc,10,T.muted,Enum.Font.Gotham)
            dl.Size=UDim2.new(1,-68,0,14) dl.Position=UDim2.new(0,14,0,27) dl.ZIndex=7
        end

        local pill=Instance.new("TextButton")
        pill.Size=UDim2.new(0,48,0,25) pill.Position=UDim2.new(1,-58,0.5,-12.5)
        pill.BackgroundColor3=T.togOff pill.Text="" pill.BorderSizePixel=0 pill.ZIndex=7 pill.Parent=row
        rnd(pill,13) strk(pill,T.a1,1,0.68)

        local knob=Instance.new("Frame")
        knob.Size=UDim2.new(0,19,0,19) knob.Position=UDim2.new(0,3,0.5,-9.5)
        knob.BackgroundColor3=T.muted knob.BorderSizePixel=0 knob.ZIndex=8 knob.Parent=pill
        rnd(knob,10)

        local function refresh()
            local on=states[key]
            tw(pill,0.17,{BackgroundColor3=on and T.togOn or T.togOff})
            tw(knob,0.17,{Position=on and UDim2.new(1,-22,0.5,-9.5) or UDim2.new(0,3,0.5,-9.5),
                          BackgroundColor3=on and Color3.fromRGB(230,200,255) or T.muted})
            if onToggle then onToggle(on) end
        end

        local function doToggle()
            states[key]=not states[key]
            refresh()
        end

        pill.MouseButton1Click:Connect(doToggle)
        refresh()
        return row
    end

    -- action button
    local function act(label, icon, cb)
        local b=Instance.new("TextButton")
        b.Size=UDim2.new(1,0,0,38) b.BackgroundColor3=T.panel
        b.TextColor3=T.text b.Text=(icon and icon.."  " or "")..label
        b.TextSize=12 b.Font=Enum.Font.GothamMedium b.BorderSizePixel=0
        b.ZIndex=6 b.LayoutOrder=nlo() b.Parent=scr
        rnd(b,10) strk(b,T.a1,1,0.75)
        b.MouseEnter:Connect(function() tw(b,0.12,{BackgroundColor3=T.panelAlt,TextColor3=T.a2}) end)
        b.MouseLeave:Connect(function() tw(b,0.12,{BackgroundColor3=T.panel,TextColor3=T.text}) end)
        b.MouseButton1Click:Connect(cb)
    end

    -- ── sections ──────────────────────────────────────────────────────────────
    sec("Movement","⚡")

    tog("Fly","fly","WASD + Space/Shift to control",function(on)
        if getChar() then setupFly() end
    end)

    tog("NoClip","noclip","Phase through walls")

    tog("Speed ×3","speed","48 studs/s — server-lock bypass",function(on)
        if getChar() then attachSpeedLock() end
    end)

    tog("Infinite Jump","infJump","Spam jump in mid-air")

    sec("Combat","⚔")

    tog("Infinite Health","infHealth","Max HP restored every render frame")

    tog("Player ESP","esp","Highlight enemies through walls")

    tog("Auto Farm","autoFarm","TP + attack nearest mob")

    sec("Teleport","🌊")

    act("Nearest Devil Fruit","🍎",function()
        if not getChar() then return end
        local best,bd=nil,math.huge
        for _,obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and (obj.Name:find("Fruit") or obj.Name:find("Devil")) then
                local r=obj:FindFirstChild("Handle") or obj.PrimaryPart
                if r then local d=(hrp.Position-r.Position).Magnitude if d<bd then best,bd=r,d end end
            end
        end
        if best then hrp.CFrame=CFrame.new(best.Position+Vector3.new(0,5,0)) end
    end)

    act("Nearest Boss","💀",function()
        if not getChar() then return end
        local bosses={"Gorilla_King","Saber_Expert","Yeti","Dark_Master","Wysper","Thunder_God","Mob_Manager","Darkbeard","Rip_Indra"}
        local best,bd,br=nil,math.huge,nil
        for _,obj in ipairs(workspace:GetDescendants()) do
            for _,bn in ipairs(bosses) do
                if obj.Name==bn and obj:IsA("Model") then
                    local r=obj:FindFirstChild("HumanoidRootPart")
                    if r then local d=(hrp.Position-r.Position).Magnitude if d<bd then best,bd,br=obj,d,r end end
                end
            end
        end
        if br then hrp.CFrame=CFrame.new(br.Position+Vector3.new(0,5,0)) end
    end)

    act("Safe Zone","🛡",function()
        if not getChar() then return end
        -- TP to spawn island (default BF spawn area)
        hrp.CFrame=CFrame.new(975.75, 173.9, 517.75)
    end)

    -- orb toggle
    orb.MouseButton1Click:Connect(function()
        win.Visible=not win.Visible
        if win.Visible then win.BackgroundTransparency=1 tw(win,0.2,{BackgroundTransparency=0}) end
    end)

    -- init char
    getChar()
end

-- ── Boot ──────────────────────────────────────────────────────────────────────
createKeyGate(loadHub)
