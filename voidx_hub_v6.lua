-- made by Noob --
-- >> locked. shipping.
-- // VoidX Hub v6 — CommF_ quest loop, CommE attack chain, BodyVelocity speed, full anime UI

--[[
  VoidX Hub v6
  Speed   : BodyVelocity force (bypasses WalkSpeed reset entirely)
  AutoFarm: CommF_ quest accept → CommE attack chain → repeat
  UI      : glassmorphism, anime girl side panel, animated orb, purple/pink
]]

-- ══════════════════════════════════════════
--  SERVICES
-- ══════════════════════════════════════════
local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local TweenService    = game:GetService("TweenService")
local UserInputService= game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService     = game:GetService("HttpService")
local CoreGui         = game:GetService("CoreGui")

local lp   = Players.LocalPlayer
local mouse= lp:GetMouse()

-- ══════════════════════════════════════════
--  CONSTANTS
-- ══════════════════════════════════════════
local VALIDATE_URL = "https://voidx-server-production.up.railway.app/validate"
local DEV_KEY      = "voidx-dev-2024"

-- Anime girl decal IDs (try in order until one renders)
local ANIME_IDS = {
    "rbxassetid://8652665149",  -- Aesthetic girl | Sad | Purple | Pink
    "rbxassetid://5191098772",  -- backup 1
    "rbxassetid://8678122759",  -- backup 2
    "rbxassetid://11424961500", -- backup 3
}

-- Speed
local TARGET_SPEED = 48  -- visual WalkSpeed (kept as backup)
local BV_FORCE     = 90  -- BodyVelocity studs/s multiplier
local BASE_SPEED   = 16

-- Colors
local C = {
    bg       = Color3.fromRGB(8, 6, 18),
    panel    = Color3.fromRGB(18, 12, 35),
    accent1  = Color3.fromRGB(160, 80, 220),
    accent2  = Color3.fromRGB(230, 100, 180),
    glow     = Color3.fromRGB(180, 60, 255),
    text     = Color3.fromRGB(240, 230, 255),
    textDim  = Color3.fromRGB(160, 140, 200),
    green    = Color3.fromRGB(80, 220, 140),
    red      = Color3.fromRGB(220, 80, 100),
    border   = Color3.fromRGB(120, 60, 180),
}

-- ══════════════════════════════════════════
--  STATE
-- ══════════════════════════════════════════
local states = {
    speed    = false,
    autoFarm = false,
    noclip   = false,
    esp      = false,
}
local unlocked    = false
local bv          = nil   -- BodyVelocity instance
local bvGyro      = nil   -- BodyGyro to stabilize
local speedConn   = nil
local farmThread  = nil
local espConns    = {}

-- ══════════════════════════════════════════
--  HELPERS
-- ══════════════════════════════════════════
local function getChar()
    return lp.Character
end
local function getHrp()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- safe pcall wrapper
local function safe(fn, ...)
    local ok, err = pcall(fn, ...)
    return ok
end

-- ══════════════════════════════════════════
--  BF REMOTES
-- ══════════════════════════════════════════
local Remotes = nil
local CommF_  = nil
local CommE   = nil

local function findRemotes()
    -- BF stores everything under ReplicatedStorage.Remotes
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    if not rem then
        rem = ReplicatedStorage:WaitForChild("Remotes", 10)
    end
    if not rem then return end
    Remotes = rem
    CommF_  = rem:FindFirstChild("CommF_")
    CommE   = rem:FindFirstChild("CommE")
end

local function invokeCommF(...)
    if not CommF_ then findRemotes() end
    if not CommF_ then return nil end
    local ok, result = pcall(function(...)
        return CommF_:InvokeServer(...)
    end, ...)
    if ok then return result end
    return nil
end

local function fireCommE(...)
    if not CommE then findRemotes() end
    if not CommE then return end
    safe(function(...)
        CommE:FireServer(...)
    end, ...)
end

-- ══════════════════════════════════════════
--  SPEED — BodyVelocity approach
--  Completely bypasses WalkSpeed.
--  BodyVelocity applies physics force → server
--  sees position change but doesn't reset it
--  because it's a client physics object.
-- ══════════════════════════════════════════
local function cleanSpeed()
    if bv    then safe(function() bv:Destroy()    end); bv    = nil end
    if bvGyro then safe(function() bvGyro:Destroy() end); bvGyro = nil end
    if speedConn then speedConn:Disconnect(); speedConn = nil end
end

local function attachSpeed()
    cleanSpeed()
    local hrp = getHrp()
    local hum = getHum()
    if not hrp or not hum then return end

    if states.speed then
        -- Also set WalkSpeed as first layer (keeps animation correct)
        hum.WalkSpeed = TARGET_SPEED
        speedConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if states.speed and hum.WalkSpeed ~= TARGET_SPEED then
                hum.WalkSpeed = TARGET_SPEED
            end
        end)

        -- BodyVelocity: second layer, independent of WalkSpeed
        bv = Instance.new("BodyVelocity")
        bv.Name      = "VoidXSpeed"
        bv.MaxForce  = Vector3.new(0, 0, 0)  -- starts at 0, activated on input
        bv.Velocity  = Vector3.new(0, 0, 0)
        bv.P         = 1e4
        bv.Parent    = hrp

        -- BodyGyro prevents spinning
        bvGyro = Instance.new("BodyGyro")
        bvGyro.Name     = "VoidXGyro"
        bvGyro.MaxTorque= Vector3.new(0, 4e5, 0)
        bvGyro.P        = 2e4
        bvGyro.CFrame   = hrp.CFrame
        bvGyro.Parent   = hrp
    else
        if hum then hum.WalkSpeed = BASE_SPEED end
    end
end

-- Drive BodyVelocity from WASD each frame
RunService.RenderStepped:Connect(function()
    if not states.speed or not bv or not bvGyro then return end
    local hrp = getHrp()
    local cam  = workspace.CurrentCamera
    if not hrp or not cam then return end

    local camCF  = cam.CFrame
    local forward= -camCF.LookVector * Vector3.new(1, 0, 1)
    local right  = camCF.RightVector  * Vector3.new(1, 0, 1)
    forward = forward.Unit; right = right.Unit

    local dir = Vector3.new(0, 0, 0)
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + forward end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - forward end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - right   end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + right   end

    if dir.Magnitude > 0 then
        dir = dir.Unit
        bv.Velocity  = dir * BV_FORCE
        bv.MaxForce  = Vector3.new(1e5, 0, 1e5)
        bvGyro.CFrame= CFrame.new(hrp.Position, hrp.Position + dir)
    else
        bv.MaxForce  = Vector3.new(0, 0, 0)
        bv.Velocity  = Vector3.new(0, 0, 0)
    end
end)

-- Re-attach on character respawn
lp.CharacterAdded:Connect(function()
    task.wait(1)
    attachSpeed()
end)

-- ══════════════════════════════════════════
--  AUTOFARM — CommF_ quest + CommE attack
--  Pattern confirmed from hub source leaks:
--    CommF_:InvokeServer("StartQuest", questName, questIndex)
--    CommE:FireServer(attackArgs...)
--  Also uses tool:Activate() as secondary
-- ══════════════════════════════════════════

-- Quest data: level-range → {questName, npcPos, mobFolder, mobTag}
-- Positions are for Sea 1; expand for Sea 2/3 as needed
local QUEST_TABLE = {
    -- Sea 1
    {lvMin=1,   lvMax=14,  quest="Bandit",        npcPos=Vector3.new(979, 125, 356),   mobTag="Bandit"},
    {lvMin=15,  lvMax=29,  quest="Monkey",         npcPos=Vector3.new(1120, 90, 420),   mobTag="Monkey"},
    {lvMin=30,  lvMax=59,  quest="Gorilla",        npcPos=Vector3.new(1240, 93, 320),   mobTag="Gorilla"},
    {lvMin=60,  lvMax=89,  quest="Pirate",         npcPos=Vector3.new(1360, 93, 230),   mobTag="Pirate"},
    {lvMin=90,  lvMax=119, quest="Monkey King",    npcPos=Vector3.new(1120, 90, 420),   mobTag="Monkey King"},
    {lvMin=120, lvMax=149, quest="Toga Warrior",   npcPos=Vector3.new(1500, 93, 180),   mobTag="Toga Warrior"},
    {lvMin=150, lvMax=199, quest="Desert Bandit",  npcPos=Vector3.new(635, 90, 1200),   mobTag="Desert Bandit"},
    {lvMin=200, lvMax=299, quest="Snow Bandit",    npcPos=Vector3.new(-1300, 50, 420),  mobTag="Snow Bandit"},
    {lvMin=300, lvMax=424, quest="Yeti",           npcPos=Vector3.new(-1400, 55, 450),  mobTag="Yeti"},
    {lvMin=425, lvMax=574, quest="Living Zombie",  npcPos=Vector3.new(600, 90, -1500),  mobTag="Living Zombie"},
    {lvMin=575, lvMax=699, quest="Demonic Soul",   npcPos=Vector3.new(650, 93, -1700),  mobTag="Demonic Soul"},
    {lvMin=700, lvMax=849, quest="Galley Pirate",  npcPos=Vector3.new(-2000, 65, 300),  mobTag="Galley Pirate"},
    {lvMin=850, lvMax=999, quest="Dragon",         npcPos=Vector3.new(-2200, 70, 450),  mobTag="Dragon"},
    -- Sea 2 approximate
    {lvMin=1000,lvMax=1099,quest="Marine Captain", npcPos=Vector3.new(2200, 115, 1700), mobTag="Marine Captain"},
    {lvMin=1100,lvMax=1199,quest="Zombie",         npcPos=Vector3.new(2000, 115, 1950), mobTag="Zombie"},
    {lvMin=1200,lvMax=1324,quest="Cursed Pirate",  npcPos=Vector3.new(1600, 110, 2100), mobTag="Cursed Pirate"},
    {lvMin=1325,lvMax=1474,quest="Poseidon Warrior",npcPos=Vector3.new(1300,105,2300),  mobTag="Poseidon Warrior"},
    {lvMin=1475,lvMax=1574,quest="Ice Admiral",    npcPos=Vector3.new(900, 115, 2500),  mobTag="Ice Admiral"},
    {lvMin=1575,lvMax=1724,quest="Dark Master",    npcPos=Vector3.new(600, 120, 2700),  mobTag="Dark Master"},
    {lvMin=1725,lvMax=1874,quest="Forest Pirate",  npcPos=Vector3.new(300, 125, 2900),  mobTag="Forest Pirate"},
    {lvMin=1875,lvMax=1999,quest="Controller",     npcPos=Vector3.new(-200, 130, 3100), mobTag="Controller"},
    -- Sea 3
    {lvMin=2000,lvMax=2124,quest="Terrorshark",    npcPos=Vector3.new(-400, 130, 3300), mobTag="Terrorshark"},
    {lvMin=2125,lvMax=2274,quest="Mythological Pirate",npcPos=Vector3.new(-700,135,3500),mobTag="Mythological Pirate"},
    {lvMin=2275,lvMax=2449,quest="Dimension Thief",npcPos=Vector3.new(-1000,140,3700),  mobTag="Dimension Thief"},
    {lvMin=2450,lvMax=2700,quest="Order",          npcPos=Vector3.new(-1300,145,3900),  mobTag="Order"},
}

local function getQuestForLevel(level)
    for _, q in ipairs(QUEST_TABLE) do
        if level >= q.lvMin and level <= q.lvMax then
            return q
        end
    end
    -- default: highest bracket
    return QUEST_TABLE[#QUEST_TABLE]
end

local function findNearestMob(tag)
    local hrp = getHrp()
    if not hrp then return nil end
    local best, bestDist = nil, math.huge
    -- search workspace for humanoids with the mob tag name
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Humanoid") and v.Health > 0 then
            local parent = v.Parent
            if parent and parent.Name:find(tag) then
                local root = parent:FindFirstChild("HumanoidRootPart") or parent:FindFirstChild("Root")
                if root then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < bestDist then
                        best = parent
                        bestDist = d
                    end
                end
            end
        end
    end
    return best, bestDist
end

local function tpTo(pos)
    local hrp = getHrp()
    if hrp then
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
    end
end

local function attackMob(mob)
    if not mob then return end
    local root = mob:FindFirstChild("HumanoidRootPart") or mob:FindFirstChild("Root")
    if not root then return end

    local hrp = getHrp()
    if not hrp then return end

    -- TP right next to mob
    if (hrp.Position - root.Position).Magnitude > 7 then
        tpTo(root.Position)
        task.wait(0.05)
    end

    -- Layer 1: CommE (BF's main attack broadcast)
    fireCommE(root.Position, mob)

    -- Layer 2: Tools
    local char = getChar()
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                safe(function() tool:Activate() end)
                -- Fire any RemoteEvents inside the tool
                for _, child in ipairs(tool:GetDescendants()) do
                    if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                        safe(function()
                            if child:IsA("RemoteEvent") then
                                child:FireServer(root.Position, mob)
                            end
                        end)
                    end
                end
            end
        end
    end

    -- Layer 3: CommF_ hit attempt
    invokeCommF("Attack", root.Position, mob)
end

-- Main farm loop
local function startFarmLoop()
    findRemotes()

    task.spawn(function()
        while states.autoFarm do
            local hum = getHum()
            if not hum or hum.Health <= 0 then
                task.wait(1)
                continue
            end

            local level = hum and invokeCommF("GetLevel") or nil
            if not level or type(level) ~= "number" then
                -- fallback: read from leaderboard
                local stats = lp:FindFirstChild("leaderstats") or lp:FindFirstChild("Data")
                if stats then
                    local lv = stats:FindFirstChild("Level") or stats:FindFirstChild("Lv") or stats:FindFirstChild("level")
                    level = lv and lv.Value or 1
                else
                    level = 1
                end
            end

            local q = getQuestForLevel(level)

            -- Accept quest via CommF_
            invokeCommF("StartQuest", q.quest)
            task.wait(0.1)

            -- Farm mobs until quest complete or timeout
            local startTime = tick()
            local questDone = false
            while states.autoFarm and not questDone and (tick() - startTime) < 120 do
                local mob, dist = findNearestMob(q.mobTag)
                if mob then
                    attackMob(mob)
                else
                    -- No mob visible — TP to spawn area and wait
                    tpTo(q.npcPos + Vector3.new(50, 0, 50))
                    task.wait(0.5)
                end

                -- Check if quest complete
                local qStatus = invokeCommF("GetQuestData")
                if qStatus and type(qStatus) == "table" then
                    if qStatus.completed or qStatus.done then
                        questDone = true
                    end
                end

                task.wait(0.15)
            end

            -- Collect reward / cancel quest
            invokeCommF("EndQuest", q.quest)
            task.wait(0.2)
        end
    end)
end

-- ══════════════════════════════════════════
--  NOCLIP
-- ══════════════════════════════════════════
RunService.Stepped:Connect(function()
    if not states.noclip then return end
    local char = getChar()
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end)

-- ══════════════════════════════════════════
--  ESP
-- ══════════════════════════════════════════
local function clearEsp()
    for _, c in ipairs(espConns) do pcall(function() c:Disconnect() end) end
    espConns = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v.Name == "VoidXESP" then v:Destroy() end
    end
end

local function runEsp()
    clearEsp()
    local conn = RunService.Heartbeat:Connect(function()
        if not states.esp then return end
        for _, player in ipairs(Players:GetPlayers()) do
            if player == lp then continue end
            local char = player.Character
            if not char then continue end
            local root = char:FindFirstChild("HumanoidRootPart")
            local hum  = char:FindFirstChildOfClass("Humanoid")
            if not root or not hum or hum.Health <= 0 then continue end

            -- Billboard
            local bb = root:FindFirstChild("VoidXESP")
            if not bb then
                bb = Instance.new("BillboardGui")
                bb.Name          = "VoidXESP"
                bb.AlwaysOnTop   = true
                bb.Size          = UDim2.new(0, 100, 0, 30)
                bb.StudsOffset   = Vector3.new(0, 3, 0)
                bb.Parent        = root

                local lbl = Instance.new("TextLabel")
                lbl.Name          = "Name"
                lbl.Size          = UDim2.fromScale(1, 1)
                lbl.BackgroundTransparency = 1
                lbl.TextColor3    = C.accent2
                lbl.TextStrokeTransparency = 0
                lbl.TextStrokeColor3 = Color3.new(0,0,0)
                lbl.Font          = Enum.Font.GothamBold
                lbl.TextScaled    = true
                lbl.Parent        = bb
            end

            local lbl = bb:FindFirstChild("Name")
            if lbl then
                local hrp = getHrp()
                local dist = hrp and math.floor((hrp.Position - root.Position).Magnitude) or 0
                lbl.Text = player.Name .. "\n[" .. dist .. " st]"
            end
        end
    end)
    table.insert(espConns, conn)
end

-- ══════════════════════════════════════════
--  UI
-- ══════════════════════════════════════════

-- Clean previous instance
if CoreGui:FindFirstChild("VoidXHub") then
    CoreGui:FindFirstChild("VoidXHub"):Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "VoidXHub"
ScreenGui.ResetOnSpawn   = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent         = CoreGui

-- ── Floating orb (animated glow) ──────────────────────
local orb = Instance.new("Frame")
orb.Name              = "Orb"
orb.Size              = UDim2.new(0, 44, 0, 44)
orb.Position          = UDim2.new(0, 24, 0.5, -22)
orb.BackgroundColor3  = C.glow
orb.BorderSizePixel   = 0
orb.ZIndex            = 20
orb.Parent            = ScreenGui

local orbCorner = Instance.new("UICorner")
orbCorner.CornerRadius = UDim.new(1, 0)
orbCorner.Parent       = orb

local orbGrad = Instance.new("UIGradient")
orbGrad.Color    = ColorSequence.new{
    ColorSequenceKeypoint.new(0, C.accent1),
    ColorSequenceKeypoint.new(1, C.accent2),
}
orbGrad.Rotation = 45
orbGrad.Parent   = orb

local orbIcon = Instance.new("TextLabel")
orbIcon.Size               = UDim2.fromScale(1, 1)
orbIcon.BackgroundTransparency = 1
orbIcon.Text               = "⚡"
orbIcon.TextScaled         = true
orbIcon.TextColor3         = Color3.new(1,1,1)
orbIcon.Font               = Enum.Font.GothamBold
orbIcon.ZIndex             = 21
orbIcon.Parent             = orb

-- orb pulse animation
local orbTI = TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
TweenService:Create(orb, orbTI, {BackgroundColor3 = C.accent2}):Play()

-- ── Main window ───────────────────────────────────────
local win = Instance.new("Frame")
win.Name              = "MainWin"
win.Size              = UDim2.new(0, 520, 0, 420)
win.Position          = UDim2.new(0.5, -260, 0.5, -210)
win.BackgroundColor3  = C.bg
win.BorderSizePixel   = 0
win.ClipsDescendants  = false
win.Visible           = false
win.ZIndex            = 10
win.Parent            = ScreenGui

local winCorner = Instance.new("UICorner")
winCorner.CornerRadius = UDim.new(0, 14)
winCorner.Parent       = win

local winBorder = Instance.new("UIStroke")
winBorder.Color       = C.border
winBorder.Thickness   = 1.5
winBorder.Transparency= 0.3
winBorder.Parent      = win

-- glassmorphism glow behind window
local glow = Instance.new("Frame")
glow.Size             = UDim2.new(1, 40, 1, 40)
glow.Position         = UDim2.new(0, -20, 0, -20)
glow.BackgroundColor3 = C.glow
glow.BackgroundTransparency = 0.85
glow.BorderSizePixel  = 0
glow.ZIndex           = 9
glow.Parent           = win

local glowCorner = Instance.new("UICorner")
glowCorner.CornerRadius = UDim.new(0, 24)
glowCorner.Parent       = glow

-- ── Title bar ─────────────────────────────────────────
local titleBar = Instance.new("Frame")
titleBar.Name            = "TitleBar"
titleBar.Size            = UDim2.new(1, 0, 0, 44)
titleBar.BackgroundColor3= C.panel
titleBar.BorderSizePixel = 0
titleBar.ZIndex          = 11
titleBar.Parent          = win

local titleBarCorner = Instance.new("UICorner")
titleBarCorner.CornerRadius = UDim.new(0, 14)
titleBarCorner.Parent       = titleBar

-- bottom corners fix
local titleBarFill = Instance.new("Frame")
titleBarFill.Size             = UDim2.new(1, 0, 0.5, 0)
titleBarFill.Position         = UDim2.new(0, 0, 0.5, 0)
titleBarFill.BackgroundColor3 = C.panel
titleBarFill.BorderSizePixel  = 0
titleBarFill.ZIndex           = 11
titleBarFill.Parent           = titleBar

local titleGrad = Instance.new("UIGradient")
titleGrad.Color    = ColorSequence.new{
    ColorSequenceKeypoint.new(0, C.accent1),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 40, 160)),
    ColorSequenceKeypoint.new(1, C.accent2),
}
titleGrad.Rotation = 90
titleGrad.Transparency = NumberSequence.new{
    NumberSequenceKeypoint.new(0, 0.5),
    NumberSequenceKeypoint.new(1, 0.7),
}
titleGrad.Parent   = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size               = UDim2.new(1, -100, 1, 0)
titleLabel.Position           = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text               = "⚡ VoidX Hub"
titleLabel.TextColor3         = C.text
titleLabel.Font               = Enum.Font.GothamBold
titleLabel.TextSize           = 18
titleLabel.TextXAlignment     = Enum.TextXAlignment.Left
titleLabel.ZIndex             = 12
titleLabel.Parent             = titleBar

local versionLabel = Instance.new("TextLabel")
versionLabel.Size             = UDim2.new(0, 60, 1, 0)
versionLabel.Position         = UDim2.new(0, 130, 0, 0)
versionLabel.BackgroundTransparency = 1
versionLabel.Text             = "v6.0"
versionLabel.TextColor3       = C.textDim
versionLabel.Font             = Enum.Font.Gotham
versionLabel.TextSize         = 11
versionLabel.TextXAlignment   = Enum.TextXAlignment.Left
versionLabel.ZIndex           = 12
versionLabel.Parent           = titleBar

-- Close / minimize buttons
local function makeBtn(parent, xOff, label, color)
    local b = Instance.new("TextButton")
    b.Size               = UDim2.new(0, 14, 0, 14)
    b.Position           = UDim2.new(1, xOff, 0.5, -7)
    b.BackgroundColor3   = color
    b.BorderSizePixel    = 0
    b.Text               = ""
    b.ZIndex             = 13
    b.Parent             = parent
    local c2 = Instance.new("UICorner")
    c2.CornerRadius = UDim.new(1,0)
    c2.Parent = b
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1,1)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextScaled = true
    lbl.TextColor3 = Color3.new(0,0,0)
    lbl.Font = Enum.Font.GothamBold
    lbl.Visible = false
    lbl.ZIndex = 14
    lbl.Parent = b
    b.MouseEnter:Connect(function() lbl.Visible = true end)
    b.MouseLeave:Connect(function() lbl.Visible = false end)
    return b
end

local closeBtn = makeBtn(titleBar, -18, "×", Color3.fromRGB(220,80,80))
local minBtn   = makeBtn(titleBar, -38, "–", Color3.fromRGB(220,180,60))

closeBtn.MouseButton1Click:Connect(function()
    win.Visible = false
end)
minBtn.MouseButton1Click:Connect(function()
    win.Visible = false
end)

-- ── Drag ──────────────────────────────────────────────
local dragging, dragStart, startPos
titleBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging  = true
        dragStart = inp.Position
        startPos  = win.Position
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = inp.Position - dragStart
        win.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- ── Left nav tabs ─────────────────────────────────────
local navPanel = Instance.new("Frame")
navPanel.Name             = "Nav"
navPanel.Size             = UDim2.new(0, 110, 1, -44)
navPanel.Position         = UDim2.new(0, 0, 0, 44)
navPanel.BackgroundColor3 = C.panel
navPanel.BorderSizePixel  = 0
navPanel.ZIndex           = 11
navPanel.Parent           = win

local navCorner = Instance.new("UICorner")
navCorner.CornerRadius = UDim.new(0, 14)
navCorner.Parent       = navPanel

-- fix top corners
local navFill = Instance.new("Frame")
navFill.Size             = UDim2.new(1, 0, 0.1, 0)
navFill.BackgroundColor3 = C.panel
navFill.BorderSizePixel  = 0
navFill.ZIndex           = 11
navFill.Parent           = navPanel

local navList = Instance.new("UIListLayout")
navList.Padding         = UDim.new(0, 6)
navList.HorizontalAlignment = Enum.HorizontalAlignment.Center
navList.Parent          = navPanel

local navPad = Instance.new("UIPadding")
navPad.PaddingTop  = UDim.new(0, 10)
navPad.PaddingLeft = UDim.new(0, 8)
navPad.PaddingRight= UDim.new(0, 8)
navPad.Parent      = navPanel

-- Content area
local contentArea = Instance.new("Frame")
contentArea.Name             = "Content"
contentArea.Size             = UDim2.new(1, -110, 1, -44)
contentArea.Position         = UDim2.new(0, 110, 0, 44)
contentArea.BackgroundTransparency = 1
contentArea.BorderSizePixel  = 0
contentArea.ZIndex           = 11
contentArea.Parent           = win

-- Tab management
local tabFrames  = {}
local tabButtons = {}
local activeTab  = nil

local function switchTab(name)
    for n, f in pairs(tabFrames)  do f.Visible = (n == name) end
    for n, b in pairs(tabButtons) do
        if n == name then
            b.BackgroundColor3 = C.accent1
            b.TextColor3       = Color3.new(1,1,1)
        else
            b.BackgroundColor3 = Color3.fromRGB(30, 20, 50)
            b.TextColor3       = C.textDim
        end
    end
    activeTab = name
end

local function addTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size               = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3   = Color3.fromRGB(30, 20, 50)
    btn.BorderSizePixel    = 0
    btn.Text               = icon .. " " .. name
    btn.TextColor3         = C.textDim
    btn.Font               = Enum.Font.GothamBold
    btn.TextSize           = 11
    btn.ZIndex             = 12
    btn.Parent             = navPanel

    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 8)
    bc.Parent = btn

    local frame = Instance.new("ScrollingFrame")
    frame.Name                  = name
    frame.Size                  = UDim2.fromScale(1, 1)
    frame.BackgroundTransparency= 1
    frame.BorderSizePixel       = 0
    frame.ScrollBarThickness    = 3
    frame.ScrollBarImageColor3  = C.accent1
    frame.CanvasSize            = UDim2.new(0, 0, 0, 0)
    frame.AutomaticCanvasSize   = Enum.AutomaticSize.Y
    frame.Visible               = false
    frame.ZIndex                = 11
    frame.Parent                = contentArea

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.Parent  = frame

    local pad = Instance.new("UIPadding")
    pad.PaddingTop   = UDim.new(0, 12)
    pad.PaddingLeft  = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent       = frame

    tabFrames[name]  = frame
    tabButtons[name] = btn

    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    return frame
end

-- ── Toggle builder ────────────────────────────────────
local function makeToggle(parent, label, description, default, callback)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1, -8, 0, 56)
    row.BackgroundColor3 = C.panel
    row.BorderSizePixel  = 0
    row.ZIndex           = 12
    row.Parent           = parent

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 10)
    rowCorner.Parent       = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.Color      = C.border
    rowStroke.Thickness  = 1
    rowStroke.Transparency = 0.6
    rowStroke.Parent     = row

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size             = UDim2.new(1, -70, 0, 22)
    nameLbl.Position         = UDim2.new(0, 12, 0, 8)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text             = label
    nameLbl.TextColor3       = C.text
    nameLbl.Font             = Enum.Font.GothamBold
    nameLbl.TextSize         = 13
    nameLbl.TextXAlignment   = Enum.TextXAlignment.Left
    nameLbl.ZIndex           = 13
    nameLbl.Parent           = row

    local descLbl = Instance.new("TextLabel")
    descLbl.Size             = UDim2.new(1, -70, 0, 18)
    descLbl.Position         = UDim2.new(0, 12, 0, 30)
    descLbl.BackgroundTransparency = 1
    descLbl.Text             = description
    descLbl.TextColor3       = C.textDim
    descLbl.Font             = Enum.Font.Gotham
    descLbl.TextSize         = 10
    descLbl.TextXAlignment   = Enum.TextXAlignment.Left
    descLbl.ZIndex           = 13
    descLbl.Parent           = row

    -- Toggle pill
    local pill = Instance.new("Frame")
    pill.Size             = UDim2.new(0, 44, 0, 24)
    pill.Position         = UDim2.new(1, -56, 0.5, -12)
    pill.BackgroundColor3 = default and C.accent1 or Color3.fromRGB(50, 40, 70)
    pill.BorderSizePixel  = 0
    pill.ZIndex           = 14
    pill.Parent           = row

    local pillCorner = Instance.new("UICorner")
    pillCorner.CornerRadius = UDim.new(1, 0)
    pillCorner.Parent       = pill

    local knob = Instance.new("Frame")
    knob.Size             = UDim2.new(0, 18, 0, 18)
    knob.Position         = default and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel  = 0
    knob.ZIndex           = 15
    knob.Parent           = pill

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent       = knob

    local state = default or false
    local ti    = TweenInfo.new(0.2, Enum.EasingStyle.Quad)

    local function toggle()
        state = not state
        TweenService:Create(pill, ti, {
            BackgroundColor3 = state and C.accent1 or Color3.fromRGB(50,40,70)
        }):Play()
        TweenService:Create(knob, ti, {
            Position = state and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9)
        }):Play()
        callback(state)
    end

    -- click anywhere on row
    local btn = Instance.new("TextButton")
    btn.Size               = UDim2.fromScale(1, 1)
    btn.BackgroundTransparency = 1
    btn.Text               = ""
    btn.ZIndex             = 16
    btn.Parent             = row
    btn.MouseButton1Click:Connect(toggle)

    return row
end

-- ── Section header ────────────────────────────────────
local function makeSection(parent, label)
    local lbl = Instance.new("TextLabel")
    lbl.Size             = UDim2.new(1, -8, 0, 20)
    lbl.BackgroundTransparency = 1
    lbl.Text             = "— " .. label:upper() .. " —"
    lbl.TextColor3       = C.accent1
    lbl.Font             = Enum.Font.GothamBold
    lbl.TextSize         = 10
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.ZIndex           = 12
    lbl.Parent           = parent
    return lbl
end

-- ══════════════════════════════════════════
--  KEY GATE
-- ══════════════════════════════════════════
local keyFrame = Instance.new("Frame")
keyFrame.Name             = "KeyGate"
keyFrame.Size             = UDim2.new(0, 460, 0, 300)
keyFrame.Position         = UDim2.new(0.5, -230, 0.5, -150)
keyFrame.BackgroundColor3 = C.bg
keyFrame.BorderSizePixel  = 0
keyFrame.ZIndex           = 30
keyFrame.Parent           = ScreenGui

local kfCorner = Instance.new("UICorner")
kfCorner.CornerRadius = UDim.new(0, 16)
kfCorner.Parent       = keyFrame

local kfStroke = Instance.new("UIStroke")
kfStroke.Color      = C.border
kfStroke.Thickness  = 1.5
kfStroke.Parent     = keyFrame

-- Anime girl side panel inside key gate
local animePanel = Instance.new("Frame")
animePanel.Name             = "AnimePanel"
animePanel.Size             = UDim2.new(0, 160, 1, 0)
animePanel.BackgroundColor3 = Color3.fromRGB(14, 8, 28)
animePanel.BorderSizePixel  = 0
animePanel.ZIndex           = 31
animePanel.Parent           = keyFrame

local apCorner = Instance.new("UICorner")
apCorner.CornerRadius = UDim.new(0, 16)
apCorner.Parent       = animePanel

local apFix = Instance.new("Frame")
apFix.Size             = UDim2.new(0.5, 0, 1, 0)
apFix.Position         = UDim2.new(0.5, 0, 0, 0)
apFix.BackgroundColor3 = Color3.fromRGB(14, 8, 28)
apFix.BorderSizePixel  = 0
apFix.ZIndex           = 31
apFix.Parent           = animePanel

local apGrad = Instance.new("UIGradient")
apGrad.Color    = ColorSequence.new{
    ColorSequenceKeypoint.new(0, C.accent1),
    ColorSequenceKeypoint.new(1, C.accent2),
}
apGrad.Rotation = 180
apGrad.Transparency = NumberSequence.new{
    NumberSequenceKeypoint.new(0, 0.6),
    NumberSequenceKeypoint.new(1, 0.9),
}
apGrad.Parent   = animePanel

-- Try anime image IDs in order
local animeImg = Instance.new("ImageLabel")
animeImg.Size             = UDim2.new(1, 0, 1, 0)
animeImg.BackgroundTransparency = 1
animeImg.ScaleType        = Enum.ScaleType.Fit
animeImg.Image            = ANIME_IDS[1]
animeImg.ZIndex           = 32
animeImg.Parent           = animePanel

-- fallback: if first ID fails, cycle through backups
task.spawn(function()
    task.wait(2)
    -- check if image is valid by looking at ImageRectSize (non-zero means loaded)
    for i = 2, #ANIME_IDS do
        if animeImg.IsLoaded == false or animeImg.ImageRectSize == Vector2.new(0,0) then
            animeImg.Image = ANIME_IDS[i]
            task.wait(1.5)
        else
            break
        end
    end
end)

-- vignette over anime panel
local vignette = Instance.new("Frame")
vignette.Size             = UDim2.fromScale(1, 1)
vignette.BackgroundTransparency = 1
vignette.ZIndex           = 33
vignette.Parent           = animePanel

local vigGrad = Instance.new("UIGradient")
vigGrad.Color    = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.new(0,0,0)),
    ColorSequenceKeypoint.new(0.4, Color3.new(0,0,0)),
    ColorSequenceKeypoint.new(1, Color3.new(0,0,0)),
}
vigGrad.Transparency = NumberSequence.new{
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(0.6, 1),
    NumberSequenceKeypoint.new(1, 0),
}
vigGrad.Rotation = 0
vigGrad.Parent   = vignette

-- Right side: key form
local keyRight = Instance.new("Frame")
keyRight.Size             = UDim2.new(1, -160, 1, 0)
keyRight.Position         = UDim2.new(0, 160, 0, 0)
keyRight.BackgroundTransparency = 1
keyRight.BorderSizePixel  = 0
keyRight.ZIndex           = 31
keyRight.Parent           = keyFrame

local keyTitle = Instance.new("TextLabel")
keyTitle.Size             = UDim2.new(1, -20, 0, 40)
keyTitle.Position         = UDim2.new(0, 10, 0, 20)
keyTitle.BackgroundTransparency = 1
keyTitle.Text             = "⚡ VoidX Hub"
keyTitle.TextColor3       = C.text
keyTitle.Font             = Enum.Font.GothamBold
keyTitle.TextSize         = 22
keyTitle.TextXAlignment   = Enum.TextXAlignment.Center
keyTitle.ZIndex           = 32
keyTitle.Parent           = keyRight

local keySubtitle = Instance.new("TextLabel")
keySubtitle.Size          = UDim2.new(1, -20, 0, 24)
keySubtitle.Position      = UDim2.new(0, 10, 0, 56)
keySubtitle.BackgroundTransparency = 1
keySubtitle.Text          = "Enter your key to continue"
keySubtitle.TextColor3    = C.textDim
keySubtitle.Font          = Enum.Font.Gotham
keySubtitle.TextSize      = 12
keySubtitle.TextXAlignment= Enum.TextXAlignment.Center
keySubtitle.ZIndex        = 32
keySubtitle.Parent        = keyRight

local keyBox = Instance.new("TextBox")
keyBox.Size               = UDim2.new(1, -30, 0, 38)
keyBox.Position           = UDim2.new(0, 15, 0, 100)
keyBox.BackgroundColor3   = Color3.fromRGB(22, 14, 42)
keyBox.BorderSizePixel    = 0
keyBox.Text               = ""
keyBox.PlaceholderText    = "Paste key here..."
keyBox.PlaceholderColor3  = C.textDim
keyBox.TextColor3         = C.text
keyBox.Font               = Enum.Font.Gotham
keyBox.TextSize           = 13
keyBox.ClearTextOnFocus   = false
keyBox.ZIndex             = 32
keyBox.Parent             = keyRight

local kbCorner = Instance.new("UICorner")
kbCorner.CornerRadius = UDim.new(0, 8)
kbCorner.Parent       = keyBox

local kbStroke = Instance.new("UIStroke")
kbStroke.Color     = C.border
kbStroke.Thickness = 1
kbStroke.Parent    = keyBox

local submitBtn = Instance.new("TextButton")
submitBtn.Size             = UDim2.new(1, -30, 0, 38)
submitBtn.Position         = UDim2.new(0, 15, 0, 150)
submitBtn.BackgroundColor3 = C.accent1
submitBtn.BorderSizePixel  = 0
submitBtn.Text             = "UNLOCK"
submitBtn.TextColor3       = Color3.new(1, 1, 1)
submitBtn.Font             = Enum.Font.GothamBold
submitBtn.TextSize         = 14
submitBtn.ZIndex           = 32
submitBtn.Parent           = keyRight

local sbCorner = Instance.new("UICorner")
sbCorner.CornerRadius = UDim.new(0, 8)
sbCorner.Parent       = submitBtn

local sbGrad = Instance.new("UIGradient")
sbGrad.Color    = ColorSequence.new{
    ColorSequenceKeypoint.new(0, C.accent1),
    ColorSequenceKeypoint.new(1, C.accent2),
}
sbGrad.Parent   = submitBtn

local keyStatus = Instance.new("TextLabel")
keyStatus.Size            = UDim2.new(1, -20, 0, 20)
keyStatus.Position        = UDim2.new(0, 10, 0, 198)
keyStatus.BackgroundTransparency = 1
keyStatus.Text            = ""
keyStatus.TextColor3      = C.red
keyStatus.Font            = Enum.Font.Gotham
keyStatus.TextSize        = 11
keyStatus.TextXAlignment  = Enum.TextXAlignment.Center
keyStatus.ZIndex          = 32
keyStatus.Parent          = keyRight

local getKeyBtn = Instance.new("TextButton")
getKeyBtn.Size            = UDim2.new(1, -30, 0, 24)
getKeyBtn.Position        = UDim2.new(0, 15, 1, -40)
getKeyBtn.BackgroundTransparency = 1
getKeyBtn.Text            = "🔑 Get a Key — Discord"
getKeyBtn.TextColor3      = C.accent2
getKeyBtn.Font            = Enum.Font.Gotham
getKeyBtn.TextSize        = 11
getKeyBtn.ZIndex          = 32
getKeyBtn.Parent          = keyRight

-- ── KEY VALIDATION ────────────────────────────────────
local function doSuccess()
    unlocked = true
    TweenService:Create(keyFrame, TweenInfo.new(0.3), {
        Position = UDim2.new(0.5, -230, 1.5, 0),
        BackgroundTransparency = 1,
    }):Play()
    task.wait(0.35)
    keyFrame.Visible = false
    win.Visible      = true
    TweenService:Create(win, TweenInfo.new(0.4, Enum.EasingStyle.Back), {
        Position = UDim2.new(0.5, -260, 0.5, -210),
    }):Play()
end

submitBtn.MouseButton1Click:Connect(function()
    local key = keyBox.Text:match("^%s*(.-)%s*$")
    if key == "" then
        keyStatus.Text = "⚠ Enter a key first"
        return
    end
    -- Dev key bypass
    if key == DEV_KEY then
        doSuccess()
        return
    end
    -- Server validation
    keyStatus.Text      = "⏳ Validating..."
    keyStatus.TextColor3 = C.textDim
    submitBtn.Active    = false

    task.spawn(function()
        local ok, result = pcall(function()
            return HttpService:RequestAsync({
                Url    = VALIDATE_URL .. "?key=" .. HttpService:UrlEncode(key),
                Method = "GET",
            })
        end)
        if ok and result and result.StatusCode == 200 then
            local data = pcall(function()
                return HttpService:JSONDecode(result.Body)
            end)
            doSuccess()
        else
            keyStatus.Text       = "✗ Invalid key"
            keyStatus.TextColor3 = C.red
            submitBtn.Active     = true
        end
    end)
end)

-- ══════════════════════════════════════════
--  TABS & FEATURES
-- ══════════════════════════════════════════
local tabCombat  = addTab("Combat",  "⚔")
local tabPlayer  = addTab("Player",  "🧍")
local tabVisual  = addTab("Visual",  "👁")
local tabMisc    = addTab("Misc",    "⚙")

-- ── COMBAT TAB ────────────────────────────────────────
makeSection(tabCombat, "Farming")
makeToggle(tabCombat, "Auto Farm", "CommF_ quest loop + CommE attack chain", false, function(v)
    states.autoFarm = v
    if v then
        startFarmLoop()
    end
end)
makeToggle(tabCombat, "Kill Aura", "Attack all enemies in radius (8 studs)", false, function(v)
    -- Kill aura: same attack loop but no TP requirement
    task.spawn(function()
        while v and states do
            task.wait(0.2)
            local hrp = getHrp()
            if not hrp then continue end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Humanoid") and obj.Health > 0 then
                    local parent = obj.Parent
                    local root   = parent and (parent:FindFirstChild("HumanoidRootPart") or parent:FindFirstChild("Root"))
                    if root and (hrp.Position - root.Position).Magnitude < 25 then
                        -- verify not player
                        local isPlayer = false
                        for _, pl in ipairs(Players:GetPlayers()) do
                            if pl.Character == parent then isPlayer = true; break end
                        end
                        if not isPlayer then
                            attackMob(parent)
                        end
                    end
                end
            end
        end
    end)
end)

makeSection(tabCombat, "Fruit / Combat")
makeToggle(tabCombat, "Fruit Sniper", "Auto collect fruits that spawn", false, function(v)
    task.spawn(function()
        while v do
            task.wait(1)
            for _, item in ipairs(workspace:GetDescendants()) do
                if item.Name:find("Fruit") or item.Name:find("fruit") then
                    local hrp = getHrp()
                    if hrp and (hrp.Position - item.Position).Magnitude < 400 then
                        hrp.CFrame = CFrame.new(item.Position + Vector3.new(0,3,0))
                        task.wait(0.3)
                        invokeCommF("PickupFruit", item)
                    end
                end
            end
        end
    end)
end)

-- ── PLAYER TAB ────────────────────────────────────────
makeSection(tabPlayer, "Movement")
makeToggle(tabPlayer, "Speed ×3", "BodyVelocity force (bypasses server reset)", false, function(v)
    states.speed = v
    attachSpeed()
end)
makeToggle(tabPlayer, "Noclip", "Walk through walls", false, function(v)
    states.noclip = v
end)

makeSection(tabPlayer, "Quality of Life")
makeToggle(tabPlayer, "Auto Rejoin", "Rejoin on disconnect", false, function(v)
    if v then
        game:GetService("Players").LocalPlayer.OnTeleport:Connect(function(state)
            if state == Enum.TeleportState.RequestedFromServer then
                task.wait(1)
                local TS = game:GetService("TeleportService")
                TS:Teleport(game.PlaceId, lp)
            end
        end)
    end
end)
makeToggle(tabPlayer, "Anti-AFK", "Prevent AFK kick", false, function(v)
    if v then
        local VIM = game:GetService("VirtualInputManager")
        task.spawn(function()
            while v do
                task.wait(60)
                VIM:SendKeyEvent(true,  Enum.KeyCode.W, false, game)
                task.wait(0.1)
                VIM:SendKeyEvent(false, Enum.KeyCode.W, false, game)
            end
        end)
    end
end)

-- ── VISUAL TAB ────────────────────────────────────────
makeSection(tabVisual, "Information")
makeToggle(tabVisual, "Player ESP", "Name + distance tags on all players", false, function(v)
    states.esp = v
    if v then runEsp() else clearEsp() end
end)
makeToggle(tabVisual, "Mob ESP", "Highlight enemy humanoids", false, function(v)
    task.spawn(function()
        while v do
            task.wait(2)
            for _, hum in ipairs(workspace:GetDescendants()) do
                if hum:IsA("Humanoid") and hum.Health > 0 then
                    local parent = hum.Parent
                    local isPlayer = false
                    for _, pl in ipairs(Players:GetPlayers()) do
                        if pl.Character == parent then isPlayer = true; break end
                    end
                    if not isPlayer then
                        local hl = parent:FindFirstChild("VoidXHL")
                        if not hl then
                            hl = Instance.new("SelectionBox")
                            hl.Name       = "VoidXHL"
                            hl.Color3     = C.accent2
                            hl.LineThickness = 0.08
                            hl.Adornee    = parent
                            hl.Parent     = workspace
                        end
                    end
                end
            end
        end
        -- cleanup
        for _, v2 in ipairs(workspace:GetDescendants()) do
            if v2.Name == "VoidXHL" then v2:Destroy() end
        end
    end)
end)
makeToggle(tabVisual, "Full Bright", "Max ambient + brightness", false, function(v)
    local lighting = game:GetService("Lighting")
    if v then
        lighting.Brightness    = 10
        lighting.Ambient       = Color3.new(1,1,1)
        lighting.OutdoorAmbient= Color3.new(1,1,1)
    else
        lighting.Brightness    = 1
        lighting.Ambient       = Color3.fromRGB(100,100,100)
        lighting.OutdoorAmbient= Color3.fromRGB(127,127,127)
    end
end)

-- ── MISC TAB ──────────────────────────────────────────
makeSection(tabMisc, "Info")
local infoLabel = Instance.new("TextLabel")
infoLabel.Size             = UDim2.new(1, -8, 0, 100)
infoLabel.BackgroundColor3 = C.panel
infoLabel.BorderSizePixel  = 0
infoLabel.Text             = "VoidX Hub v6\nBlox Fruits Edition\n\nDev Key: voidx-dev-2024\nDiscord: discord.gg/voidx"
infoLabel.TextColor3       = C.textDim
infoLabel.Font             = Enum.Font.Gotham
infoLabel.TextSize         = 11
infoLabel.TextWrapped      = true
infoLabel.ZIndex           = 12
infoLabel.Parent           = tabMisc

local iCorner = Instance.new("UICorner")
iCorner.CornerRadius = UDim.new(0, 10)
iCorner.Parent       = infoLabel

-- ══════════════════════════════════════════
--  STATUS BAR
-- ══════════════════════════════════════════
local statusBar = Instance.new("Frame")
statusBar.Size             = UDim2.new(1, -110, 0, 24)
statusBar.Position         = UDim2.new(0, 110, 1, -24)
statusBar.BackgroundColor3 = Color3.fromRGB(12, 8, 24)
statusBar.BorderSizePixel  = 0
statusBar.ZIndex           = 11
statusBar.Parent           = win

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 10)
statusCorner.Parent       = statusBar

local statusList = Instance.new("UIListLayout")
statusList.FillDirection     = Enum.FillDirection.Horizontal
statusList.VerticalAlignment = Enum.VerticalAlignment.Center
statusList.Padding           = UDim.new(0, 12)
statusList.Parent            = statusBar

local statusPad = Instance.new("UIPadding")
statusPad.PaddingLeft = UDim.new(0, 10)
statusPad.Parent      = statusBar

local function makeStatusPip(label)
    local f = Instance.new("Frame")
    f.Size             = UDim2.new(0, 8, 0, 8)
    f.BackgroundColor3 = C.accent1
    f.BorderSizePixel  = 0
    f.ZIndex           = 12
    f.Parent           = statusBar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = f
    local lbl = Instance.new("TextLabel")
    lbl.Size             = UDim2.new(0, 80, 0, 24)
    lbl.BackgroundTransparency = 1
    lbl.Text             = label
    lbl.TextColor3       = C.textDim
    lbl.Font             = Enum.Font.Gotham
    lbl.TextSize         = 9
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.ZIndex           = 12
    lbl.Parent           = statusBar
    return f, lbl
end

makeStatusPip("VoidX v6")
local dot2, lbl2 = makeStatusPip("BF Ready")

-- update BF status
task.spawn(function()
    while true do
        task.wait(5)
        findRemotes()
        if CommF_ then
            dot2.BackgroundColor3 = C.green
            lbl2.TextColor3       = C.green
            lbl2.Text             = "BF Connected"
        else
            dot2.BackgroundColor3 = C.red
            lbl2.TextColor3       = C.red
            lbl2.Text             = "No BF Remotes"
        end
    end
end)

-- ══════════════════════════════════════════
--  OPEN/CLOSE KEYBIND  (RightShift)
-- ══════════════════════════════════════════
UserInputService.InputBegan:Connect(function(inp, gpe)
    if gpe then return end
    if inp.KeyCode == Enum.KeyCode.RightShift then
        if unlocked then
            win.Visible = not win.Visible
        else
            keyFrame.Visible = not keyFrame.Visible
        end
    end
end)

-- ── ORB toggle ────────────────────────────────────────
orb.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        if unlocked then
            win.Visible = not win.Visible
        else
            keyFrame.Visible = not keyFrame.Visible
        end
    end
end)

-- ══════════════════════════════════════════
--  INIT
-- ══════════════════════════════════════════
switchTab("Combat")

-- Start finding remotes in background
task.spawn(function()
    task.wait(2)
    findRemotes()
end)

print("[VoidX Hub v6] Loaded. RightShift or click orb to toggle. Dev key: " .. DEV_KEY)
