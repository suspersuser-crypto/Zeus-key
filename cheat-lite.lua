-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 1/16
-- core: services + config
-- ============================================================

print("[zeusx-lite] v3.4 · part 1/16 — start")

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Workspace    = game:GetService("Workspace")
local HttpService  = game:GetService("HttpService")
local CoreGui      = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Stats        = game:GetService("Stats")
local Lighting     = game:GetService("Lighting")

local LocalPlayer  = Players.LocalPlayer
local Camera       = Workspace.CurrentCamera

local CFG_DIR    = "zeusx"
if isfolder and not isfolder(CFG_DIR) then pcall(makefolder, CFG_DIR) end

local function log(tag, ...)
    local parts = {...}
    local msg = "[zeusx-lite][" .. tostring(tag) .. "]"
    for _, v in ipairs(parts) do msg = msg .. " " .. tostring(v) end
    pcall(print, msg)
end
getgenv().zeusx_log = log

getgenv().zeusx_cfg = {
    Aim = {
        Enabled=false, FOV=120, Smooth=0.35, FastSmooth=0.9,
        Key=Enum.UserInputType.MouseButton2, FastKey=Enum.KeyCode.LeftShift,
        Visible=true, StrictTeam=true, FriendCheck=true,
        Part="auto", Mode="camera",
        Prediction=false, PredictionStrength=0.5,
        IgnoreDying=true, DyingHpPct=15,
        TargetLockMs=180, Curve=true, FovCircle=false,
        HitPriority=false,
        HitPriorityOrder={"Head","UpperTorso","HumanoidRootPart","LowerTorso"},
        TargetMemory=false,
        MemorySize=5,
        MemoryCooldownMs=8000,
        Presets = {
            verySmooth = { Smooth=0.15, FastSmooth=0.40 },
            medium     = { Smooth=0.35, FastSmooth=0.90 },
            fast       = { Smooth=0.70, FastSmooth=1.00 },
            insane     = { Smooth=0.95, FastSmooth=1.00 },
        },
    },
    Silent = {
        Enabled=false, HitChance=100,
        StrictTeam=true, FriendCheck=true,
        RequireVisible=false, Part="auto",
        FreezeMs=200, PerShotCooldownMs=30,
        SubstitutionMode="all",
        PartRotation=false,
        PartRotationList={"Head","UpperTorso","Head","HumanoidRootPart"},
        PartRotationIndex=1,
    },
    Trigger = {
        Enabled=false, Mode="esp-box",
        Key=Enum.UserInputType.MouseButton1, AlwaysOn=false,
        Delay=0.06, AutoDelay=true, RandomizeDelay=0.30,
        WallCheck=true, StrictTeam=true, FriendCheck=true,
        MinDist=0, MaxDist=2000,
        HpMin=0, HpMax=100000,
        PixelRadius=40, HitboxRadius=45,
        RequireTool=true, FireMode="both",
        Burst=1, BurstGapMs=50,
        PrefireMs=0, AfterKillMs=0, RatePerSec=0,
        PreferHead=true, IgnoreDying=true, DyingHpPct=15,
        WeaponBlacklist={}, WeaponWhitelist={}, WhitelistMode=false,
        UniversalFov=200,
        PrefireEnabled=false,
        PrefireDistance=100,
        PrefireFOV=15,
    },
    ESP = {
        Enabled=false, Box=true, Name=true, Health=true, Distance=true,
        Tracer=false, HeadDot=false, Skeleton=false, Chams=false, OffScreen=false,
        StrictTeam=true, FriendCheck=true, ShowTeammates=false,
        MaxDist=3000, HpFormat="hp", TracerStyle="bottom",
        BoxColor=Color3.fromRGB(170,120,255),
        SkeletonColor=Color3.fromRGB(220,180,255),
        ChamsColor=Color3.fromRGB(255,80,80),
        DistanceColor=true, InterpSpeed=1.0,
        BoxFill=false,
        BoxFillTransparency=0.85,
        EnemyTeamColor=false,
        SkeletonMultiColor=true,
        SkeletonHeadColor=Color3.fromRGB(255,80,80),
        SkeletonArmColor=Color3.fromRGB(255,220,120),
        SkeletonLegColor=Color3.fromRGB(120,220,255),
        DistanceRings=false,
        DistanceRingRadii={50, 100, 200},
        DistanceRingColor=Color3.fromRGB(180,130,255),
    },
    Wallhack = {
        Enabled=false, Mode="chams-only",
        ChamsColor=Color3.fromRGB(255,80,80), ChamsFill=0.6,
        Transparent=0.15,
        ClearTerrain=false, ClearDecor=true,
        RestoreOnDisable=true,
    },
    Noclip = { Enabled=false, Key=Enum.KeyCode.N, IncludeHRP=true },
    Fly = { Enabled=false, Speed=60, Key=Enum.KeyCode.F, Mode="normal" },
    Move = {
        LongJump=false,
        LongJumpKey=Enum.KeyCode.Space,
        LongJumpPower=100,
        AntiFall=false,
        AntiFallThreshold=80,
        AutoClimb=false,
        AutoClimbHeight=8,
    },
    Team = { Friends={}, Whitelist={} },
    Misc = {
        Watermark=true, PanicKey=Enum.KeyCode.End,
        Hitsound=false, HitsoundVolume=0.4,
        KillNotify=false,
        Killstreak=false,
        FpsMonitor=false, PingMonitor=false,
        CustomCrosshair=false, CrosshairColor=Color3.fromRGB(255,80,80),
        CrosshairSize=14, CrosshairThickness=2,
        WatermarkText="Zeus-X Lite v3.4",
        DiscordRP=false,
        CompactMode=false,
        AutoSaveSlot="default",
        SaveOnChange=false,
    },
    Anti = {
        FakeReaction=false,
        FakeReactionMinMs=150,
        FakeReactionMaxMs=250,
        AimMissChance=0,
        AutoDisableOnLag=false,
        LagThresholdMs=300,
        KickWarning=true,
        SessionTimeLimit=false,
        SessionTimeLimitMin=180,
        SuspiciousCheck=true,
    },
    UI = { SearchOpen=false, TooltipsEnabled=true, KeybindsOpen=false },
}
getgenv().zeusx_Config = getgenv().zeusx_cfg

log("part", "1/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 2/16
-- team detection + helpers + config save/load
-- ============================================================

local Players     = game:GetService("Players")
local Workspace   = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera
local CFG_DIR     = "zeusx"

local teamCache = {}
task.spawn(function() while task.wait(5) do teamCache = {} end end)

local IGNORE_NAMES = { TheMlgShep=true, R15_Dummy=true, Dummy=true }
local SUSPICIOUS_KEYWORDS = {
    "admin","moder","staff","owner","dev",
    "youtube","yt ","verified","official","roblox",
}

local function isSuspicious(m)
    local cfg = getgenv().zeusx_cfg
    if not cfg.Anti.SuspiciousCheck then return false end
    local name = string.lower(m.Name)
    for _, kw in ipairs(SUSPICIOUS_KEYWORDS) do
        if string.find(name, kw, 1, true) then return true end
    end
    return false
end
getgenv().zeusx_isSuspicious = isSuspicious

local function hasParts(m)
    if not m or not m.Parent or not m:IsA("Model") then return false end
    return m:FindFirstChildOfClass("Humanoid")
       and m:FindFirstChild("Head", true)
       and m:FindFirstChild("HumanoidRootPart", true)
end

local function isGarbage(m)
    if not hasParts(m) then return true end
    if m == LocalPlayer.Character then return true end
    if IGNORE_NAMES[m.Name] then return true end
    local h = m:FindFirstChildOfClass("Humanoid")
    if not h then return true end
    if h.MaxHealth == math.huge or h.MaxHealth <= 0 or h.MaxHealth > 1e6 then return true end
    return false
end

local WS_CONTAINERS = {
    "Characters","Entities","Actors","Players","Living","Units","Combatants",
    "Fighters","Dummies","Bots","Enemies","Mobs","Monsters","NPCs","Pool","Active",
    "Zombies","Targets","AIs",
}

local function collectPlayers()
    local l = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and not isGarbage(p.Character) then
            table.insert(l, p.Character)
        end
    end
    return l
end

local function collectWorkspace()
    local l = {}
    for _, m in ipairs(Workspace:GetChildren()) do
        if not isGarbage(m) then
            local h = m:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 then table.insert(l, m) end
        end
    end
    for _, name in ipairs(WS_CONTAINERS) do
        local f = Workspace:FindFirstChild(name)
        if f then
            for _, m in ipairs(f:GetChildren()) do
                if not isGarbage(m) then
                    local h = m:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then table.insert(l, m) end
                end
            end
        end
    end
    return l
end

local scanMode = "players"
task.spawn(function()
    while task.wait(2) do
        local nP = #collectPlayers()
        local nW = #collectWorkspace()
        if nP >= nW and nP > 0 then scanMode = "players"
        elseif nW > nP then scanMode = "workspace" end
    end
end)

local function getTargets()
    if scanMode == "workspace" then return collectWorkspace()
    else return collectPlayers() end
end

local function getHumanoid(m) return m and m:FindFirstChildOfClass("Humanoid") end
local function getHead(m)     return m and m:FindFirstChild("Head", true) end
local function getRoot(m)     return m and m:FindFirstChild("HumanoidRootPart", true) end

local function isAlive(m)
    local h = getHumanoid(m)
    if h then return h.Health > 0 end
    return getHead(m) ~= nil
end

local function partPos(m, p)
    if p == "Head" then local x = getHead(m); return x and x.Position end
    if p == "HumanoidRootPart" then local x = getRoot(m); return x and x.Position end
    local x = m:FindFirstChild(p, true); return x and x.Position
end

local function resolvePart(m, requested)
    if requested ~= "auto" then return requested end
    if getHead(m) then return "Head" end
    if getRoot(m) then return "HumanoidRootPart" end
    for _, p in ipairs(m:GetDescendants()) do
        if p:IsA("BasePart") then return p.Name end
    end
    return "Head"
end

local function w2s(pos)
    local sp, on = Camera:WorldToViewportPoint(pos)
    if not on then return nil end
    return Vector2.new(sp.X, sp.Y), sp.Z
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function isVisible(m, p)
    local part = resolvePart(m, p or "auto")
    local t = partPos(m, part)
    if not t then return false end
    rayParams.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
    local hit = Workspace:Raycast(Camera.CFrame.Position, t - Camera.CFrame.Position, rayParams)
    if not hit then return true end
    return hit.Instance and hit.Instance:IsDescendantOf(m)
end

local function getPlayerOf(m)
    local plr = Players:FindFirstChild(m.Name)
    if plr then return plr end
    local uid = m:GetAttribute("UserId") or m:GetAttribute("OwnerId")
    if uid then
        for _, p in ipairs(Players:GetPlayers()) do
            if tostring(p.UserId) == tostring(uid) then return p end
        end
    end
    return nil
end

local function resolveTeamStrict(o)
    if not o then return nil end
    if o:IsA("Player") then
        if o.Team then return "T:" .. tostring(o.Team) end
        if o.TeamColor then return "C:" .. tostring(o.TeamColor) end
        local a = o:GetAttribute("Team") or o:GetAttribute("TeamId")
              or o:GetAttribute("TeamName") or o:GetAttribute("team")
        if a then return "A:" .. tostring(a) end
    end
    if o:IsA("Model") then
        local a = o:GetAttribute("Team") or o:GetAttribute("TeamId")
              or o:GetAttribute("TeamName") or o:GetAttribute("team")
        if a then return "A:" .. tostring(a) end
    end
    return nil
end

local function resolveTeamSoft(o)
    if not o then return nil end
    if o:IsA("Player") and o.Team then return "T:" .. tostring(o.Team) end
    return nil
end

local function getMyTeamId(strict)
    return strict and resolveTeamStrict(LocalPlayer) or resolveTeamSoft(LocalPlayer)
end

local function getTargetTeamId(m, strict)
    local key = m.Name .. (strict and ":s" or ":w")
    if teamCache[key] ~= nil then return teamCache[key] end
    local plr = getPlayerOf(m)
    local t = strict
        and ((plr and resolveTeamStrict(plr)) or resolveTeamStrict(m))
        or ((plr and resolveTeamSoft(plr)) or resolveTeamSoft(m))
    teamCache[key] = t
    return t
end

local function isSameTeam(m, strict)
    if m.Name == LocalPlayer.Name then return true end
    local a = getMyTeamId(strict)
    local b = getTargetTeamId(m, strict)
    if a == nil or b == nil then return false end
    return a == b
end

local function getTeamColor(m)
    local plr = getPlayerOf(m)
    if plr and plr.TeamColor then return plr.TeamColor.Color end
    if plr and plr.Team then return plr.Team.TeamColor.Color end
    return nil
end

local function isFriend(m)
    local cfg = getgenv().zeusx_cfg
    local plr = getPlayerOf(m)
    if not plr then return false end
    for _, f in ipairs(cfg.Team.Friends) do
        if tostring(f) == tostring(plr.UserId) then return true end
    end
    return false
end

local function inList(list, name)
    for _, n in ipairs(list) do if n == name then return true end end
    return false
end

local function shouldIgnore(m, opts)
    opts = opts or {}
    local cfg = getgenv().zeusx_cfg
    if not m then return true end
    if m == LocalPlayer.Character then return true end
    if isSuspicious(m) then return true end
    if inList(cfg.Team.Whitelist, m.Name) then return true end
    if opts.FriendCheck ~= false and isFriend(m) then return true end
    local strict = (opts.StrictTeam ~= false)
    if isSameTeam(m, strict) then
        if opts.ShowTeammates then return false end
        return true
    end
    return false
end

task.spawn(function()
    pcall(function()
        local cfg = getgenv().zeusx_cfg
        if not LocalPlayer.GetFriendsAsync then return end
        local page = LocalPlayer:GetFriendsAsync()
        while true do
            for _, f in ipairs(page:GetCurrentPage()) do
                table.insert(cfg.Team.Friends, f.Id)
            end
            if page.IsFinished then break end
            page:AdvanceToNextPageAsync()
        end
    end)
end)

getgenv().zeusx_h = {
    getTargets=getTargets, getHumanoid=getHumanoid, getHead=getHead, getRoot=getRoot,
    isAlive=isAlive, partPos=partPos, resolvePart=resolvePart,
    w2s=w2s, isVisible=isVisible,
    shouldIgnore=shouldIgnore, isFriend=isFriend,
    isSameTeam=isSameTeam, getPlayerOf=getPlayerOf,
    isSuspicious=isSuspicious, getTeamColor=getTeamColor,
    collectPlayers=collectPlayers, collectWorkspace=collectWorkspace,
}

-- ============================================================
-- CONFIG SAVE / LOAD
-- ============================================================
local function deep_copy(t)
    local c = {}
    for k, v in pairs(t) do
        if type(v) == "table" then c[k] = deep_copy(v) else c[k] = v end
    end
    return c
end

local function serialize(v)
    if type(v) == "EnumItem" then return {__enum=true, t=tostring(v.EnumType), n=v.Name} end
    if typeof(v) == "Color3" then return {__color=true, r=v.R, g=v.G, b=v.B} end
    if type(v) == "table" then
        local o = {}
        for k, vv in pairs(v) do
            if not (type(k) == "table") then
                o[k] = serialize(vv)
            end
        end
        return o
    end
    return v
end

local function deserialize(v)
    if type(v) == "table" and v.__enum then
        local ok, e = pcall(function() return Enum[v.t][v.n] end)
        if ok then return e end
    end
    if type(v) == "table" and v.__color then
        return Color3.new(v.r, v.g, v.b)
    end
    if type(v) == "table" then
        local o = {}
        for k, vv in pairs(v) do o[k] = deserialize(vv) end
        return o
    end
    return v
end

local function cfg_path(slot) return CFG_DIR .. "/cfg_" .. (slot or "default") .. ".json" end

getgenv().zeusx_saveConfig = function(slot)
    if not writefile then return false end
    slot = slot or getgenv().zeusx_cfg.Misc.AutoSaveSlot or "default"
    local data = serialize(deep_copy(getgenv().zeusx_cfg))
    local ok, enc = pcall(function() return HttpService:JSONEncode(data) end)
    if not ok then return false end
    return pcall(writefile, cfg_path(slot), enc)
end

getgenv().zeusx_loadConfig = function(slot)
    if not readfile or not isfile then return false end
    slot = slot or "default"
    local p = cfg_path(slot)
    if not isfile(p) then return false end
    local ok, raw = pcall(readfile, p)
    if not ok or not raw then return false end
    local okD, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okD or type(data) ~= "table" then return false end
    data = deserialize(data)
    local cfg = getgenv().zeusx_cfg
    for section, vals in pairs(data) do
        if cfg[section] and type(vals) == "table" then
            for k, v in pairs(vals) do cfg[section][k] = v end
        end
    end
    return true
end

getgenv().zeusx_log("part", "2/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 3/16 — AIM
-- ============================================================

local Players     = game:GetService("Players")
local UIS         = game:GetService("UserInputService")
local Workspace   = game:GetService("Workspace")
local CoreGui     = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local H = getgenv().zeusx_h
if not H then
    if getgenv().zeusx_log then getgenv().zeusx_log("FATAL", "part 3/16: zeusx_h missing") end
    return
end

local aimHeld = false
local fastHeld = false
local aimLockedTarget, aimLockedAt = nil, 0
local lastReactionAt = 0
local aimMissArmed = false
local killedMemory = {}

local function cleanMemory()
    local now = tick()
    for m, t in pairs(killedMemory) do
        if now > t then killedMemory[m] = nil end
    end
end

local function isInMemory(m)
    local cfg = getgenv().zeusx_cfg.Aim
    if not cfg.TargetMemory then return false end
    local t = killedMemory[m]
    if not t then return false end
    if tick() > t then killedMemory[m] = nil; return false end
    return true
end

getgenv().zeusx_markKilled = function(m)
    local cfg = getgenv().zeusx_cfg.Aim
    if not cfg.TargetMemory then return end
    killedMemory[m] = tick() + (cfg.MemoryCooldownMs / 1000)
end

local function getRootVelocity(model)
    local hrp = H.getRoot(model)
    if not hrp then return Vector3.zero end
    local ok, v = pcall(function() return hrp.AssemblyLinearVelocity or hrp.Velocity end)
    if ok and v then return v end
    return Vector3.zero
end

local function predictPos(model, basePos, strength)
    if not strength or strength == 0 then return basePos end
    local v = getRootVelocity(model)
    local camPos = Camera.CFrame.Position
    local dist = (camPos - basePos).Magnitude
    local t = dist / 200 * strength
    return basePos + v * t
end

local function aimIgnore(m)
    local cfg = getgenv().zeusx_cfg
    return H.shouldIgnore(m, {
        StrictTeam=cfg.Aim.StrictTeam,
        FriendCheck=cfg.Aim.FriendCheck,
    })
end

local function dyingCheck(m)
    local cfg = getgenv().zeusx_cfg
    if not cfg.Aim.IgnoreDying then return true end
    local hum = H.getHumanoid(m)
    if not hum then return true end
    local pct = hum.Health / math.max(hum.MaxHealth, 1) * 100
    return pct > cfg.Aim.DyingHpPct
end

local function pickBestPart(m)
    local cfg = getgenv().zeusx_cfg.Aim
    if cfg.HitPriority then
        for _, p in ipairs(cfg.HitPriorityOrder) do
            if m:FindFirstChild(p, true) then return p end
        end
    end
    return H.resolvePart(m, cfg.Part)
end

local function scoreTargetAim(m, fov, camPos, center)
    local cfg = getgenv().zeusx_cfg
    if not H.isAlive(m) then return nil end
    if aimIgnore(m) then return nil end
    if not dyingCheck(m) then return nil end
    if isInMemory(m) then return nil end
    local part = pickBestPart(m)
    local pos = H.partPos(m, part)
    if not pos then return nil end
    if cfg.Aim.Prediction then
        pos = predictPos(m, pos, cfg.Aim.PredictionStrength)
    end
    local screen = H.w2s(pos)
    if not screen then return nil end
    local pxD = (screen - center).Magnitude
    if pxD > fov then return nil end
    if cfg.Aim.Visible and not H.isVisible(m, part) then return nil end
    local worldD = (camPos - pos).Magnitude
    local score = pxD + worldD * 0.05
    return score, m, pos
end

local function pickAimTarget()
    local cfg = getgenv().zeusx_cfg
    local now = tick()
    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    cleanMemory()

    if aimLockedTarget and (now - aimLockedAt) * 1000 < cfg.Aim.TargetLockMs then
        if H.isAlive(aimLockedTarget) and not aimIgnore(aimLockedTarget) and not isInMemory(aimLockedTarget) then
            local part = pickBestPart(aimLockedTarget)
            local pos = H.partPos(aimLockedTarget, part)
            if pos then
                if cfg.Aim.Prediction then
                    pos = predictPos(aimLockedTarget, pos, cfg.Aim.PredictionStrength)
                end
                local screen = H.w2s(pos)
                if screen and (screen - center).Magnitude <= cfg.Aim.FOV * 1.3 then
                    return aimLockedTarget, pos
                end
            end
        end
        aimLockedTarget = nil
    end

    local best, bestScore, bestPos = nil, math.huge, nil
    for _, m in ipairs(H.getTargets()) do
        local s, mm, pp = scoreTargetAim(m, cfg.Aim.FOV, camPos, center)
        if s and s < bestScore then best, bestScore, bestPos = mm, s, pp end
    end

    if best then aimLockedTarget = best; aimLockedAt = now end
    return best, bestPos
end

local function aimAt(pos)
    local cfg = getgenv().zeusx_cfg
    if cfg.Aim.Mode == "camera" then
        local camCF = Camera.CFrame
        local newCF = CFrame.new(camCF.Position, pos)
        local baseSmooth = fastHeld and cfg.Aim.FastSmooth or cfg.Aim.Smooth
        local alpha = math.clamp(baseSmooth, 0.02, 1)
        if cfg.Aim.Curve then
            local currentDir = camCF.LookVector
            local targetDir = (pos - camCF.Position).Unit
            local dot = currentDir:Dot(targetDir)
            local angleFactor = math.clamp(1 - dot, 0, 1)
            alpha = alpha * (0.4 + angleFactor * 1.2)
            alpha = math.clamp(alpha, 0.02, 0.95)
        end
        Camera.CFrame = camCF:Lerp(newCF, alpha)
    else
        local screen = H.w2s(pos)
        if not screen then return end
        local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
        local baseSmooth = fastHeld and cfg.Aim.FastSmooth or cfg.Aim.Smooth
        local delta = (screen - center) * math.clamp(baseSmooth, 0.05, 1)
        if math.abs(delta.X) < 1 and math.abs(delta.Y) < 1 then return end
        if mousemoverel then mousemoverel(delta.X, delta.Y) end
    end
end

local function updateAim()
    local cfg = getgenv().zeusx_cfg
    if not cfg.Aim.Enabled or not aimHeld then return end
    if not H.isAlive(LocalPlayer.Character) then return end

    if cfg.Anti.FakeReaction then
        local now = tick()
        if now - lastReactionAt < (cfg.Anti.FakeReactionMinMs / 1000) then return end
    end

    local target, pos = pickAimTarget()
    if not target or not pos then return end

    if cfg.Anti.FakeReaction and lastReactionAt == 0 then
        lastReactionAt = tick()
    end

    if cfg.Anti.AimMissChance > 0 and not aimMissArmed then
        if math.random(1, 100) <= cfg.Anti.AimMissChance then
            aimMissArmed = true
        end
    end

    if aimMissArmed then
        local offset = Vector3.new(
            (math.random() - 0.5) * 6,
            (math.random() - 0.5) * 4,
            (math.random() - 0.5) * 6
        )
        aimAt(pos + offset)
        task.delay(0.15, function() aimMissArmed = false end)
    else
        aimAt(pos)
    end
end

UIS.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    local cfg = getgenv().zeusx_cfg
    if i.UserInputType == cfg.Aim.Key then
        aimHeld = true
        if cfg.Anti.FakeReaction then
            lastReactionAt = tick() + math.random(
                cfg.Anti.FakeReactionMinMs,
                cfg.Anti.FakeReactionMaxMs
            ) / 1000
        end
    end
    if i.KeyCode == cfg.Aim.FastKey then fastHeld = true end
end)
UIS.InputEnded:Connect(function(i)
    local cfg = getgenv().zeusx_cfg
    if i.UserInputType == cfg.Aim.Key then
        aimHeld = false
        lastReactionAt = 0
    end
    if i.KeyCode == cfg.Aim.FastKey then fastHeld = false end
end)

local fovCircleGui, fovCircle

local function ensureFovCircle()
    if fovCircle and fovCircle.Parent and fovCircleGui and fovCircleGui.Parent then
        return
    end
    local parent = (gethui and gethui()) or CoreGui
    fovCircleGui = parent:FindFirstChild("zeusx_fovcircle")
    if not fovCircleGui then
        fovCircleGui = Instance.new("ScreenGui")
        fovCircleGui.Name = "zeusx_fovcircle"
        fovCircleGui.ResetOnSpawn = false
        fovCircleGui.IgnoreGuiInset = true
        fovCircleGui.DisplayOrder = 999
        fovCircleGui.Parent = parent
    end
    fovCircle = Instance.new("Frame")
    fovCircle.Name = "circle"
    fovCircle.BackgroundTransparency = 1
    fovCircle.BorderSizePixel = 0
    fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
    fovCircle.Parent = fovCircleGui
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(180, 130, 255)
    s.Thickness = 1.5
    s.Transparency = 0.3
    s.Parent = fovCircle
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = fovCircle
end

local function updateFovCircle()
    local cfg = getgenv().zeusx_cfg
    if not cfg.Aim.FovCircle or not cfg.Aim.Enabled then
        if fovCircle then fovCircle.Visible = false end
        return
    end
    ensureFovCircle()
    if not fovCircle then return end
    fovCircle.Visible = true
    fovCircle.Size = UDim2.new(0, cfg.Aim.FOV * 2, 0, cfg.Aim.FOV * 2)
end

getgenv().zeusx_updateAim = updateAim
getgenv().zeusx_updateFovCircle = updateFovCircle
getgenv().zeusx_log("part", "3/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 4/16 — SILENT AIM
-- ============================================================

local Players     = game:GetService("Players")
local Workspace   = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local H = getgenv().zeusx_h
if not H then
    getgenv().zeusx_log("FATAL", "part 4/16: zeusx_h missing")
    return
end

local silentTarget, silentFrozenPos = nil, nil
local silentLockedAt = 0

local function silentIgnore(m)
    local cfg = getgenv().zeusx_cfg
    return H.shouldIgnore(m, {
        StrictTeam=cfg.Silent.StrictTeam,
        FriendCheck=cfg.Silent.FriendCheck,
    })
end

local SILENT_PARTS_ORDER = { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso" }

local function silentPickPart(m)
    local cfg = getgenv().zeusx_cfg.Silent
    if cfg.PartRotation then
        local list = cfg.PartRotationList
        local idx = (cfg.PartRotationIndex - 1) % #list + 1
        local partName = list[idx]
        if m:FindFirstChild(partName, true) then return partName end
    end
    if cfg.Part ~= "auto" then
        return H.resolvePart(m, cfg.Part)
    end
    for _, p in ipairs(SILENT_PARTS_ORDER) do
        local part = m:FindFirstChild(p, true)
        if part and part:IsA("BasePart") then
            if not cfg.RequireVisible or H.isVisible(m, p) then
                return p
            end
        end
    end
    return H.resolvePart(m, "auto")
end

local function getSilentTarget()
    local cfg = getgenv().zeusx_cfg.Silent
    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    local best, bestScore, bestPos = nil, math.huge, nil
    for _, m in ipairs(H.getTargets()) do
        if H.isAlive(m) and not silentIgnore(m) then
            local part = silentPickPart(m)
            local pos = H.partPos(m, part)
            if pos then
                local visibleOk = true
                if cfg.RequireVisible then visibleOk = H.isVisible(m, part) end
                if visibleOk then
                    local sc = H.w2s(pos)
                    if sc then
                        local pxD = (sc - center).Magnitude
                        local worldD = (camPos - pos).Magnitude
                        local score = pxD + worldD * 0.05
                        if score < bestScore then best, bestScore, bestPos = m, score, pos end
                    end
                end
            end
        end
    end
    return best, bestPos
end

local function updateSilent()
    local cfg = getgenv().zeusx_cfg.Silent
    if not cfg.Enabled then
        silentTarget, silentFrozenPos = nil, nil
        return
    end
    local now = tick()
    if silentTarget and silentFrozenPos and (now - silentLockedAt) * 1000 < cfg.FreezeMs then
        if H.isAlive(silentTarget) then return end
    end
    silentTarget, silentFrozenPos = getSilentTarget()
    silentLockedAt = now
end

if hookmetamethod and getrawmetatable and setreadonly and newcclosure then
    pcall(function()
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        if not old then return end
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local cfg = getgenv().zeusx_cfg.Silent
            local method = getnamecallmethod()
            if cfg.Enabled and silentTarget and silentFrozenPos and method == "FireServer" then
                local now = tick()
                if (now - (getgenv()._silent_lastshot or 0)) * 1000 < cfg.PerShotCooldownMs then
                    return old(self, ...)
                end
                getgenv()._silent_lastshot = now
                local args = { ... }
                local mod = false
                for i = 1, #args do
                    if typeof(args[i]) == "Vector3" then
                        if cfg.SubstitutionMode == "all" then
                            args[i] = silentFrozenPos; mod = true
                        else
                            local dCam = (args[i] - Camera.CFrame.Position).Magnitude
                            if dCam > 5 then args[i] = silentFrozenPos; mod = true end
                        end
                    end
                end
                if mod then
                    if math.random(1, 100) <= cfg.HitChance then
                        if cfg.PartRotation then
                            cfg.PartRotationIndex = (cfg.PartRotationIndex % #cfg.PartRotationList) + 1
                        end
                        return old(self, table.unpack(args))
                    end
                    return nil
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
end

getgenv().zeusx_updateSilent = updateSilent
getgenv().zeusx_log("part", "4/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 5/16 — TRIGGERBOT + PREFIRE
-- ============================================================

local Players     = game:GetService("Players")
local UIS         = game:GetService("UserInputService")
local Workspace   = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local H = getgenv().zeusx_h
if not H then
    getgenv().zeusx_log("FATAL", "part 5/16: zeusx_h missing")
    return
end

local trigHeld         = false
local lastShot         = 0
local lastAutoDelay    = 0.06
local lastKillTime     = 0
local shotTimes        = {}
local trigLockedTarget = nil
local trigLockUntil    = 0
local prefireLastShot  = 0

local function inList(list, name)
    for _, n in ipairs(list) do if n == name then return true end end
    return false
end

local function getCurrentTool()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Tool")
end

local function triggerIgnore(m)
    local cfg = getgenv().zeusx_cfg.Trigger
    return H.shouldIgnore(m, {
        StrictTeam=cfg.StrictTeam,
        FriendCheck=cfg.FriendCheck,
    })
end

local function dyingCheckT(m)
    local cfg = getgenv().zeusx_cfg.Trigger
    if not cfg.IgnoreDying then return true end
    local hum = H.getHumanoid(m)
    if not hum then return true end
    local pct = hum.Health / math.max(hum.MaxHealth, 1) * 100
    return pct > cfg.DyingHpPct
end

local function toolReady(tool)
    local cfg = getgenv().zeusx_cfg.Trigger
    if not cfg.RequireTool then
        if tool then
            if cfg.WhitelistMode then
                if #cfg.WeaponWhitelist > 0 and not inList(cfg.WeaponWhitelist, tool.Name) then
                    return false
                end
            else
                if inList(cfg.WeaponBlacklist, tool.Name) then return false end
            end
        end
        return true
    end
    if not tool then return false end
    if not tool.Enabled then return false end
    local ammo = tool:FindFirstChild("Ammo") or tool:FindFirstChild("AmmoValue")
    if ammo and ammo:IsA("IntValue") and ammo.Value <= 0 then return false end
    if cfg.WhitelistMode then
        if #cfg.WeaponWhitelist > 0 and not inList(cfg.WeaponWhitelist, tool.Name) then
            return false
        end
    else
        if inList(cfg.WeaponBlacklist, tool.Name) then return false end
    end
    return true
end

local function fireWeapon()
    local cfg = getgenv().zeusx_cfg.Trigger
    local tool = getCurrentTool()
    if cfg.FireMode == "mouse1click" or cfg.FireMode == "both" then
        if mouse1click then pcall(mouse1click) end
    end
    if (cfg.FireMode == "remoteevent" or cfg.FireMode == "both") and tool then
        for _, name in ipairs({"Fire","Shoot","Attack","FireWeapon","ShootEvent","FireEvent","WeaponFire"}) do
            local r = tool:FindFirstChild(name)
            if r and r:IsA("RemoteEvent") then
                pcall(function() r:FireServer() end)
                break
            end
        end
    end
end

local function isCrosshairInEspBox(m)
    local head = H.getHead(m); local root = H.getRoot(m)
    if not head or not root then return false end
    local top = H.w2s(head.Position + Vector3.new(0, 1, 0))
    local bot = H.w2s(root.Position - Vector3.new(0, 3, 0))
    if not top or not bot then return false end
    local h = bot.Y - top.Y; local w = h * 0.5
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    return center.X >= top.X - w/2 and center.X <= top.X + w/2
       and center.Y >= top.Y and center.Y <= bot.Y
end

local function isCrosshairOnHitbox(m)
    local cfg = getgenv().zeusx_cfg.Trigger
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    local radius = cfg.HitboxRadius
    for _, part in ipairs(m:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            local sp = H.w2s(part.Position)
            if sp then
                local r = radius
                if part.Name == "Head" then r = radius * 0.7 end
                if part.Name == "UpperTorso" or part.Name == "Torso" then r = radius * 1.1 end
                if (sp - center).Magnitude < r then return true end
            end
        end
    end
    return false
end

local function isPixelHit(m)
    local cfg = getgenv().zeusx_cfg.Trigger
    local partName = cfg.PreferHead and "Head" or H.resolvePart(m, "auto")
    local part = m:FindFirstChild(partName, true)
    if not part then return false end
    local sc = H.w2s(part.Position)
    if not sc then return false end
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    return (sc - center).Magnitude < cfg.PixelRadius
end

local function universalScore(m)
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    local bestPart = nil
    local bestDist = math.huge
    for _, part in ipairs(m:GetDescendants()) do
        if part:IsA("BasePart") then
            local name = part.Name
            if name ~= "HumanoidRootPart" and not name:find("Accessory") and not name:find("Handle") then
                local sc, onScreen = H.w2s(part.Position)
                if sc and onScreen then
                    local d = (sc - center).Magnitude
                    if d < bestDist then bestDist = d; bestPart = part end
                end
            end
        end
    end
    return bestDist, bestPart
end

local function isUniversalHit(m)
    local cfg = getgenv().zeusx_cfg.Trigger
    local d, part = universalScore(m)
    if not part then return false end
    return d <= cfg.UniversalFov
end

local function getBestTriggerTarget()
    local cfg = getgenv().zeusx_cfg.Trigger
    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)

    if trigLockedTarget and tick() < trigLockUntil then
        if H.isAlive(trigLockedTarget) and not triggerIgnore(trigLockedTarget) then
            local ok = false
            if cfg.Mode == "esp-box" then ok = isCrosshairInEspBox(trigLockedTarget)
            elseif cfg.Mode == "hitbox" then ok = isCrosshairOnHitbox(trigLockedTarget)
            elseif cfg.Mode == "pixel" then ok = isPixelHit(trigLockedTarget)
            elseif cfg.Mode == "universal" then ok = isUniversalHit(trigLockedTarget) end
            if ok then return trigLockedTarget end
        end
        trigLockedTarget = nil
    end

    local best, bestScore = nil, math.huge
    for _, m in ipairs(H.getTargets()) do
        if H.isAlive(m) and not triggerIgnore(m) and dyingCheckT(m) then
            local root = H.getRoot(m)
            local hum = H.getHumanoid(m)
            if root and hum then
                local d = (camPos - root.Position).Magnitude
                if d >= cfg.MinDist and d <= cfg.MaxDist then
                    local hp = hum.Health
                    if hp >= cfg.HpMin and hp <= cfg.HpMax then
                        local wallOk = true
                        if cfg.WallCheck then
                            local part = cfg.PreferHead and "Head" or H.resolvePart(m, "auto")
                            wallOk = H.isVisible(m, part)
                        end
                        if wallOk then
                            local inAim = false
                            local score = math.huge
                            if cfg.Mode == "esp-box" then
                                inAim = isCrosshairInEspBox(m)
                                if inAim then score = 1 end
                            elseif cfg.Mode == "hitbox" then
                                inAim = isCrosshairOnHitbox(m)
                                if inAim then score = 1 end
                            elseif cfg.Mode == "pixel" then
                                local partName = cfg.PreferHead and "Head" or H.resolvePart(m, "auto")
                                local part = m:FindFirstChild(partName, true)
                                if part then
                                    local sc = H.w2s(part.Position)
                                    if sc then
                                        local pxD = (sc - center).Magnitude
                                        if pxD < cfg.PixelRadius then inAim = true; score = pxD end
                                    end
                                end
                            elseif cfg.Mode == "universal" then
                                local d2 = universalScore(m)
                                if d2 <= cfg.UniversalFov then inAim = true; score = d2 end
                            end
                            if inAim and score < bestScore then best = m; bestScore = score end
                        end
                    end
                end
            end
        end
    end

    if best then
        trigLockedTarget = best
        trigLockUntil = tick() + 0.25
    end
    return best
end

local function updatePrefire()
    local cfg = getgenv().zeusx_cfg.Trigger
    if not cfg.PrefireEnabled or not cfg.Enabled then return end
    if not H.isAlive(LocalPlayer.Character) then return end
    local now = tick()
    if now - prefireLastShot < 0.15 then return end
    local tool = getCurrentTool()
    if not toolReady(tool) then return end

    local camPos = Camera.CFrame.Position
    local camLook = Camera.CFrame.LookVector
    for _, m in ipairs(H.getTargets()) do
        if H.isAlive(m) and not triggerIgnore(m) then
            local root = H.getRoot(m)
            if root then
                local toTarget = root.Position - camPos
                local dist = toTarget.Magnitude
                if dist <= cfg.PrefireDistance and dist > 3 then
                    local dot = camLook:Dot(toTarget.Unit)
                    local angle = math.deg(math.acos(math.clamp(dot, -1, 1)))
                    if angle <= cfg.PrefireFOV and angle > 3 then
                        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if hrp and (now - prefireLastShot) > 0.2 then
                            fireWeapon()
                            prefireLastShot = now
                            return
                        end
                    end
                end
            end
        end
    end
end

local function rateLimitOk()
    local cfg = getgenv().zeusx_cfg.Trigger
    if cfg.RatePerSec <= 0 then return true end
    local now = tick()
    local cutoff = now - 1
    local new = {}
    for _, t in ipairs(shotTimes) do
        if t >= cutoff then table.insert(new, t) end
    end
    shotTimes = new
    return #shotTimes < cfg.RatePerSec
end

local function updateTrigger()
    local cfg = getgenv().zeusx_cfg.Trigger
    if not cfg.Enabled then return end
    if not cfg.AlwaysOn and not trigHeld then return end
    if not H.isAlive(LocalPlayer.Character) then return end

    local now = tick()
    if (now - lastKillTime) * 1000 < cfg.AfterKillMs then return end

    local delay = cfg.AutoDelay and lastAutoDelay or cfg.Delay
    if cfg.RandomizeDelay > 0 then
        local jitter = delay * cfg.RandomizeDelay
        delay = delay + (math.random() * 2 - 1) * jitter
        if math.random() < 0.08 then delay = delay * (1.4 + math.random() * 0.6) end
    end
    if now - lastShot < delay then return end
    if not rateLimitOk() then return end

    local tool = getCurrentTool()
    if not toolReady(tool) then return end

    local target = getBestTriggerTarget()
    if not target then return end

    if cfg.AutoDelay and tool then
        local rate = tool:GetAttribute("FireRate") or tool:GetAttribute("RPM")
        if type(rate) == "number" and rate > 0 then
            lastAutoDelay = math.max(0.03, 60 / rate * 1.05)
        else
            lastAutoDelay = cfg.Delay
        end
    end

    if cfg.PrefireMs > 0 then
        task.wait(cfg.PrefireMs / 1000)
        if not cfg.Enabled then return end
    end

    fireWeapon()
    lastShot = now
    table.insert(shotTimes, now)

    if cfg.Burst > 1 then
        task.spawn(function()
            for i = 2, cfg.Burst do
                task.wait(cfg.BurstGapMs / 1000)
                if cfg.Enabled and (cfg.AlwaysOn or trigHeld) then fireWeapon() end
            end
        end)
    end
end

UIS.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    local key = getgenv().zeusx_cfg.Trigger.Key
    if i.UserInputType == key or i.KeyCode == key then trigHeld = true end
end)
UIS.InputEnded:Connect(function(i)
    local key = getgenv().zeusx_cfg.Trigger.Key
    if i.UserInputType == key or i.KeyCode == key then trigHeld = false end
end)

getgenv().zeusx_updateTrigger = updateTrigger
getgenv().zeusx_updatePrefire = updatePrefire
getgenv().zeusx_log("part", "5/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 6/16 — ESP CORE
-- ============================================================

local CoreGui     = game:GetService("CoreGui")
local Workspace   = game:GetService("Workspace")
local Camera      = Workspace.CurrentCamera
local LocalPlayer = game:GetService("Players").LocalPlayer

local H = getgenv().zeusx_h
if not H then
    getgenv().zeusx_log("FATAL", "part 6/16: zeusx_h missing")
    return
end

local espGui, ESP

local function initESP()
    if espGui and espGui.Parent then return end
    local parent = (gethui and gethui()) or CoreGui
    espGui = Instance.new("ScreenGui")
    espGui.Name = "zeusx_esp"
    espGui.ResetOnSpawn = false
    espGui.IgnoreGuiInset = true
    espGui.DisplayOrder = 998
    espGui.Parent = parent
    ESP = setmetatable({}, { __mode = "k" })
end

local function mkLabel(color, size)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    l.Font = Enum.Font.GothamBold
    l.TextSize = size or 13
    l.TextStrokeTransparency = 0
    l.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    l.Visible = false
    l.Parent = espGui
    return l
end

local function createESP(m)
    if ESP[m] then return end
    local cfg = getgenv().zeusx_cfg
    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1; box.BorderSizePixel = 0; box.Visible = false
    box.Parent = espGui
    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = cfg.ESP.BoxColor
    fill.BackgroundTransparency = cfg.ESP.BoxFillTransparency
    fill.BorderSizePixel = 0
    fill.Visible = false
    fill.Parent = box
    local stroke = Instance.new("UIStroke")
    stroke.Color = cfg.ESP.BoxColor; stroke.Thickness = 1.5; stroke.Parent = box

    local hpBg = Instance.new("Frame")
    hpBg.BackgroundColor3 = Color3.fromRGB(20, 10, 30)
    hpBg.BorderSizePixel = 0; hpBg.Visible = false; hpBg.Parent = espGui
    local hpFill = Instance.new("Frame")
    hpFill.BackgroundColor3 = Color3.fromRGB(100, 220, 140)
    hpFill.BorderSizePixel = 0; hpFill.Size = UDim2.new(1, 0, 1, 0)
    hpFill.Parent = hpBg

    local tracer = Instance.new("Frame")
    tracer.BackgroundColor3 = Color3.fromRGB(180, 130, 255)
    tracer.BackgroundTransparency = 0.4
    tracer.BorderSizePixel = 0; tracer.Visible = false
    tracer.AnchorPoint = Vector2.new(0, 0.5); tracer.Parent = espGui

    local headDot = Instance.new("Frame")
    headDot.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    headDot.BorderSizePixel = 0; headDot.Visible = false
    headDot.Size = UDim2.new(0, 6, 0, 6)
    headDot.AnchorPoint = Vector2.new(0.5, 0.5)
    headDot.Parent = espGui
    Instance.new("UICorner", headDot).CornerRadius = UDim.new(1, 0)

    ESP[m] = {
        box = box, fill = fill, stroke = stroke, hpBg = hpBg, hpFill = hpFill,
        tracer = tracer, headDot = headDot,
        name = mkLabel(Color3.fromRGB(255, 255, 255), 13),
        hp = mkLabel(Color3.fromRGB(180, 255, 180), 11),
        dist = mkLabel(Color3.fromRGB(200, 200, 200), 11),
        _sx = nil, _sy = nil, _sw = nil, _sh = nil,
    }
end

local function destroyESP(m)
    local t = ESP[m]; if not t then return end
    for _, o in pairs(t) do
        if typeof(o) == "Instance" then pcall(function() o:Destroy() end) end
    end
    ESP[m] = nil
end

local function hideAll(t)
    t.box.Visible = false; t.fill.Visible = false; t.name.Visible = false
    t.hp.Visible = false; t.dist.Visible = false
    t.hpBg.Visible = false; t.tracer.Visible = false; t.headDot.Visible = false
end

local function lerp(a, b, alpha) return a + (b - a) * alpha end

local function renderESP()
    local cfg = getgenv().zeusx_cfg
    if not espGui or not espGui.Parent then initESP() end
    if not espGui then return end
    if not cfg.ESP.Enabled then
        for _, t in pairs(ESP) do hideAll(t) end
        return
    end
    local myPos = Camera.CFrame.Position
    local seen = {}
    local interp = math.clamp(cfg.ESP.InterpSpeed, 0.3, 1.0)

    for _, m in ipairs(H.getTargets()) do
        seen[m] = true
        local t = ESP[m]
        if not t then createESP(m); t = ESP[m] end

        local ignore = H.shouldIgnore(m, {
            StrictTeam = cfg.ESP.StrictTeam,
            FriendCheck = cfg.ESP.FriendCheck,
            ShowTeammates = cfg.ESP.ShowTeammates,
        })
        local show = H.isAlive(m) and not ignore
        local root = H.getRoot(m)
        if show and root and (myPos - root.Position).Magnitude > cfg.ESP.MaxDist then show = false end
        if not show then hideAll(t); continue end

        local head = H.getHead(m)
        local hum = H.getHumanoid(m)
        if not head or not root then hideAll(t); continue end

        local top = H.w2s(head.Position + Vector3.new(0, 1, 0))
        local bot = H.w2s(root.Position - Vector3.new(0, 3, 0))
        if not top or not bot then hideAll(t); continue end

        local targetX = top.X
        local targetY = top.Y
        local targetW = (bot.Y - top.Y) * 0.5
        local targetH = bot.Y - top.Y

        if t._sx then
            t._sx = lerp(t._sx, targetX, interp)
            t._sy = lerp(t._sy, targetY, interp)
            t._sw = lerp(t._sw, targetW, interp)
            t._sh = lerp(t._sh, targetH, interp)
        else
            t._sx, t._sy, t._sw, t._sh = targetX, targetY, targetW, targetH
        end

        local cx, cy, w, h = t._sx, t._sy, t._sw, t._sh
        local dist = (myPos - root.Position).Magnitude
        local isFriendTgt = H.isFriend(m)

        local hpNow = hum and hum.Health or 100
        local maxHpNow = hum and hum.MaxHealth or 100
        local hpRatio = math.clamp(hpNow / maxHpNow, 0, 1)

        local boxColor
        if isFriendTgt then
            boxColor = Color3.fromRGB(120, 220, 255)
        elseif cfg.ESP.EnemyTeamColor then
            local tc = H.getTeamColor(m)
            boxColor = tc or cfg.ESP.BoxColor
        elseif hpRatio < 0.3 then
            boxColor = Color3.fromRGB(255, 60, 60)
        elseif hpRatio < 0.6 then
            boxColor = Color3.fromRGB(255, 200, 60)
        elseif cfg.ESP.DistanceColor then
            local ratio = math.clamp(dist / cfg.ESP.MaxDist, 0, 1)
            boxColor = Color3.new(1, 1 - ratio, 0.3)
        else
            boxColor = cfg.ESP.BoxColor
        end
        t.stroke.Color = boxColor
        t.fill.BackgroundColor3 = boxColor

        t.box.Visible = cfg.ESP.Box
        t.box.Size = UDim2.new(0, w, 0, h)
        t.box.Position = UDim2.new(0, cx - w / 2, 0, cy)
        t.fill.Visible = cfg.ESP.BoxFill
        t.fill.Size = UDim2.new(1, 0, 1, 0)
        t.fill.BackgroundTransparency = cfg.ESP.BoxFillTransparency

        t.name.Visible = cfg.ESP.Name
        t.name.Text = m.Name
        t.name.TextColor3 = boxColor
        t.name.Size = UDim2.new(0, 200, 0, 16)
        t.name.Position = UDim2.new(0, cx - 100, 0, cy - 18)

        t.hpBg.Visible = cfg.ESP.Health
        t.hpBg.Size = UDim2.new(0, 3, 0, h)
        t.hpBg.Position = UDim2.new(0, cx - w / 2 - 6, 0, cy)
        t.hpFill.Size = UDim2.new(1, 0, hpRatio, 0)
        t.hpFill.Position = UDim2.new(0, 0, 1 - hpRatio, 0)
        t.hpFill.BackgroundColor3 = hpRatio > 0.5 and Color3.fromRGB(100, 220, 140) or Color3.fromRGB(255, 120, 140)

        t.hp.Visible = cfg.ESP.Health
        if cfg.ESP.HpFormat == "hp_max" then
            t.hp.Text = math.floor(hpNow) .. "/" .. math.floor(maxHpNow)
        elseif cfg.ESP.HpFormat == "pct" then
            t.hp.Text = math.floor(hpRatio * 100) .. "%"
        else
            t.hp.Text = math.floor(hpNow) .. " hp"
        end
        t.hp.Size = UDim2.new(0, 200, 0, 14)
        t.hp.Position = UDim2.new(0, cx - 100, 0, cy + h + 2)

        t.dist.Visible = cfg.ESP.Distance
        t.dist.Text = math.floor(dist) .. " m"
        t.dist.Size = UDim2.new(0, 200, 0, 14)
        t.dist.Position = UDim2.new(0, cx - 100, 0, cy + h + 16)

        if cfg.ESP.HeadDot then
            local headScr = H.w2s(head.Position)
            if headScr then
                t.headDot.Visible = true
                t.headDot.Position = UDim2.new(0, headScr.X, 0, headScr.Y)
            end
        else
            t.headDot.Visible = false
        end

        if cfg.ESP.Tracer then
            t.tracer.Visible = true
            local origin
            if cfg.ESP.TracerStyle == "top" then
                origin = Vector2.new(Camera.ViewportSize.X * 0.5, 0)
            elseif cfg.ESP.TracerStyle == "center" then
                origin = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
            else
                origin = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y)
            end
            local to = Vector2.new(cx, cy + h)
            local d = to - origin
            t.tracer.Size = UDim2.new(0, d.Magnitude, 0, 1)
            t.tracer.Position = UDim2.new(0, origin.X, 0, origin.Y)
            t.tracer.Rotation = math.deg(math.atan2(d.Y, d.X))
        else
            t.tracer.Visible = false
        end
    end
    for m in pairs(ESP) do
        if not seen[m] or not m.Parent then destroyESP(m) end
    end
end

getgenv().zeusx_initESP = initESP
getgenv().zeusx_renderESP = renderESP
getgenv().zeusx_log("part", "6/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 7/16 — ESP ADV
-- ============================================================

local CoreGui     = game:GetService("CoreGui")
local Workspace   = game:GetService("Workspace")
local Camera      = Workspace.CurrentCamera
local LocalPlayer = game:GetService("Players").LocalPlayer

local H = getgenv().zeusx_h
if not H then
    getgenv().zeusx_log("FATAL", "part 7/16: zeusx_h missing")
    return
end

local skelGui, SKEL = nil, nil

local R6_BONES_HEAD = { { "Head", "Torso" } }
local R6_BONES_ARM  = { { "Torso", "Left Arm" }, { "Torso", "Right Arm" } }
local R6_BONES_LEG  = { { "Torso", "Left Leg" }, { "Torso", "Right Leg" } }
local R15_BONES_HEAD = { { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" } }
local R15_BONES_ARM = {
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
}
local R15_BONES_LEG = {
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}

local function initSkeleton()
    if skelGui and skelGui.Parent then return end
    local parent = (gethui and gethui()) or CoreGui
    skelGui = Instance.new("ScreenGui")
    skelGui.Name = "zeusx_skel"
    skelGui.ResetOnSpawn = false
    skelGui.IgnoreGuiInset = true
    skelGui.DisplayOrder = 997
    skelGui.Parent = parent
    SKEL = setmetatable({}, { __mode = "k" })
end

local function createSkel(m)
    if SKEL[m] then return end
    SKEL[m] = { lines = {} }
end

local function destroySkel(m)
    if not SKEL[m] then return end
    for _, l in ipairs(SKEL[m].lines) do
        pcall(function() l:Destroy() end)
    end
    SKEL[m] = nil
end

local function drawLine(a, b, parent, color)
    if not a or not b then return nil end
    local d = b - a
    local line = Instance.new("Frame")
    line.BackgroundColor3 = color or Color3.fromRGB(220, 180, 255)
    line.BorderSizePixel = 0
    line.BackgroundTransparency = 0.15
    line.AnchorPoint = Vector2.new(0, 0.5)
    line.Size = UDim2.new(0, d.Magnitude, 0, 1)
    line.Position = UDim2.new(0, a.X, 0, a.Y)
    line.Rotation = math.deg(math.atan2(d.Y, d.X))
    line.Visible = true
    line.Parent = parent
    return line
end

local function renderSkeleton()
    local cfg = getgenv().zeusx_cfg
    if not cfg.ESP.Enabled or not cfg.ESP.Skeleton then
        if SKEL then for m in pairs(SKEL) do destroySkel(m) end end
        return
    end
    initSkeleton()
    local seen = {}
    for _, m in ipairs(H.getTargets()) do
        seen[m] = true
        local ignore = H.shouldIgnore(m, {
            StrictTeam = cfg.ESP.StrictTeam,
            FriendCheck = cfg.ESP.FriendCheck,
            ShowTeammates = cfg.ESP.ShowTeammates,
        })
        if not H.isAlive(m) or ignore then
            if SKEL[m] then destroySkel(m) end
            continue
        end
        createSkel(m)
        local data = SKEL[m]
        for _, l in ipairs(data.lines) do l.Visible = false end
        local isR15 = m:FindFirstChild("UpperTorso") ~= nil
        local headB = isR15 and R15_BONES_HEAD or R6_BONES_HEAD
        local armB = isR15 and R15_BONES_ARM or R6_BONES_ARM
        local legB = isR15 and R15_BONES_LEG or R6_BONES_LEG

        local headC = cfg.ESP.SkeletonMultiColor and cfg.ESP.SkeletonHeadColor or cfg.ESP.SkeletonColor
        local armC = cfg.ESP.SkeletonMultiColor and cfg.ESP.SkeletonArmColor or cfg.ESP.SkeletonColor
        local legC = cfg.ESP.SkeletonMultiColor and cfg.ESP.SkeletonLegColor or cfg.ESP.SkeletonColor

        local idx = 1
        local function drawGroup(bones, color)
            for _, pair in ipairs(bones) do
                local a = m:FindFirstChild(pair[1], true)
                local b = m:FindFirstChild(pair[2], true)
                if a and b then
                    local sa = H.w2s(a.Position)
                    local sb = H.w2s(b.Position)
                    if sa and sb then
                        local line = data.lines[idx]
                        if not line then
                            line = drawLine(sa, sb, skelGui, color)
                            table.insert(data.lines, line)
                        else
                            local d = sb - sa
                            line.Visible = true
                            line.BackgroundColor3 = color
                            line.Size = UDim2.new(0, d.Magnitude, 0, 1)
                            line.Position = UDim2.new(0, sa.X, 0, sa.Y)
                            line.Rotation = math.deg(math.atan2(d.Y, d.X))
                        end
                        idx = idx + 1
                    end
                end
            end
        end
        drawGroup(headB, headC)
        drawGroup(armB, armC)
        drawGroup(legB, legC)
    end
    for m in pairs(SKEL) do
        if not seen[m] or not m.Parent then destroySkel(m) end
    end
end

local chamsFolder = nil

local function renderChams()
    local cfg = getgenv().zeusx_cfg
    if not cfg.ESP.Enabled or not cfg.ESP.Chams then
        if chamsFolder then
            for _, h in ipairs(chamsFolder:GetChildren()) do h:Destroy() end
        end
        return
    end
    if not chamsFolder or not chamsFolder.Parent then
        chamsFolder = Instance.new("Folder")
        chamsFolder.Name = "zeusx_chams"
        chamsFolder.Parent = (gethui and gethui()) or CoreGui
    end
    local active = {}
    for _, m in ipairs(H.getTargets()) do
        if H.isAlive(m) and not H.shouldIgnore(m, {
            StrictTeam = cfg.ESP.StrictTeam,
            FriendCheck = cfg.ESP.FriendCheck,
            ShowTeammates = cfg.ESP.ShowTeammates,
        }) then
            active[m] = true
            local hl = chamsFolder:FindFirstChild(m.Name)
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = m.Name
                hl.Parent = chamsFolder
            end
            hl.Adornee = m
            hl.FillColor = cfg.ESP.ChamsColor
            hl.FillTransparency = 0.5
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        end
    end
    for _, h in ipairs(chamsFolder:GetChildren()) do
        if not active[h.Name] then
            h.Adornee = nil
            h:Destroy()
        end
    end
end

local arrowsGui, ARROWS = nil, nil

local function initArrows()
    if arrowsGui and arrowsGui.Parent then return end
    local parent = (gethui and gethui()) or CoreGui
    arrowsGui = Instance.new("ScreenGui")
    arrowsGui.Name = "zeusx_arrows"
    arrowsGui.ResetOnSpawn = false
    arrowsGui.IgnoreGuiInset = true
    arrowsGui.DisplayOrder = 996
    arrowsGui.Parent = parent
    ARROWS = {}
end

local function renderArrows()
    local cfg = getgenv().zeusx_cfg
    if not cfg.ESP.Enabled or not cfg.ESP.OffScreen then
        if ARROWS then for _, a in ipairs(ARROWS) do a.Visible = false end end
        return
    end
    initArrows()
    local idx = 0
    for _, m in ipairs(H.getTargets()) do
        if H.isAlive(m) and not H.shouldIgnore(m, {
            StrictTeam = cfg.ESP.StrictTeam,
            FriendCheck = cfg.ESP.FriendCheck,
            ShowTeammates = cfg.ESP.ShowTeammates,
        }) then
            local head = H.getHead(m)
            if head then
                local scr, onScreen = H.w2s(head.Position)
                if scr and not onScreen then
                    idx = idx + 1
                    if not ARROWS[idx] then
                        local f = Instance.new("TextLabel")
                        f.Size = UDim2.new(0, 60, 0, 24)
                        f.BackgroundColor3 = Color3.fromRGB(180, 130, 255)
                        f.BackgroundTransparency = 0.2
                        f.BorderSizePixel = 0
                        f.Text = "▲"
                        f.TextColor3 = Color3.fromRGB(255, 255, 255)
                        f.Font = Enum.Font.GothamBold
                        f.TextSize = 12
                        f.Parent = arrowsGui
                        Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
                        ARROWS[idx] = f
                    end
                    local arrow = ARROWS[idx]
                    arrow.Visible = true
                    local dir = (head.Position - Camera.CFrame.Position)
                    local camLook = Camera.CFrame.LookVector
                    local camRight = Camera.CFrame.RightVector
                    local rightDot = dir:Dot(camRight)
                    local forwardDot = dir:Dot(camLook)
                    local cx, cy = Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5
                    local radius = math.min(cx, cy) - 40
                    local angle = math.atan2(rightDot, forwardDot)
                    local pos = Vector2.new(cx + math.sin(angle) * radius, cy - math.cos(angle) * radius)
                    arrow.Position = UDim2.new(0, pos.X - 30, 0, pos.Y - 12)
                    arrow.Rotation = math.deg(angle)
                    local dist = (Camera.CFrame.Position - head.Position).Magnitude
                    arrow.Text = "▲ " .. math.floor(dist)
                end
            end
        end
    end
    for i = idx + 1, #ARROWS do ARROWS[i].Visible = false end
end

local ringsGui, rings = nil, {}

local function initRings()
    if ringsGui and ringsGui.Parent then return end
    local parent = (gethui and gethui()) or CoreGui
    ringsGui = Instance.new("ScreenGui")
    ringsGui.Name = "zeusx_rings"
    ringsGui.ResetOnSpawn = false
    ringsGui.IgnoreGuiInset = true
    ringsGui.DisplayOrder = 990
    ringsGui.Parent = parent
end

local function renderRings()
    local cfg = getgenv().zeusx_cfg
    if not cfg.ESP.Enabled or not cfg.ESP.DistanceRings then
        for _, r in ipairs(rings) do r.Visible = false end
        return
    end
    initRings()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local myPos = hrp.Position
    local groundY = myPos.Y - 3

    local ringIdx = 0
    for _, radius in ipairs(cfg.ESP.DistanceRingRadii) do
        local points = 32
        for i = 0, points - 1 do
            ringIdx += 1
            if not rings[ringIdx] then
                local dot = Instance.new("Frame")
                dot.BorderSizePixel = 0
                dot.Size = UDim2.new(0, 4, 0, 4)
                dot.AnchorPoint = Vector2.new(0.5, 0.5)
                dot.Parent = ringsGui
                Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
                rings[ringIdx] = dot
            end
            local ring = rings[ringIdx]
            local angle = (i / points) * math.pi * 2
            local pos = myPos + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
            pos = Vector3.new(pos.X, groundY, pos.Z)
            local scr = H.w2s(pos)
            if scr then
                ring.Visible = true
                ring.Position = UDim2.new(0, scr.X, 0, scr.Y)
                ring.BackgroundColor3 = cfg.ESP.DistanceRingColor
                ring.BackgroundTransparency = 0.3
            else
                ring.Visible = false
            end
        end
    end
    for i = ringIdx + 1, #rings do rings[i].Visible = false end
end

getgenv().zeusx_renderSkeleton = renderSkeleton
getgenv().zeusx_renderChams = renderChams
getgenv().zeusx_renderArrows = renderArrows
getgenv().zeusx_renderRings = renderRings
getgenv().zeusx_log("part", "7/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 8/16 — WALLHACK + NOCLIP + FLY
-- ============================================================

local Players     = game:GetService("Players")
local Workspace   = game:GetService("Workspace")
local UIS         = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local H = getgenv().zeusx_h
if not H then
    getgenv().zeusx_log("FATAL", "part 8/16: zeusx_h missing")
    return
end

local whFolder             = nil
local whHidden             = {}
local whHiddenCanCollide   = {}
local whActive             = false
local whLastMode           = nil
local whAppliedOnce        = false
local whConn               = nil

local function isCharacterPart(part)
    if not part or not part.Parent then return false end
    local model = part:FindFirstAncestorOfClass("Model")
    while model do
        if model:FindFirstChildOfClass("Humanoid") then return true end
        model = model:FindFirstAncestorOfClass("Model")
    end
    return false
end

local function shouldHideForWallhack(inst)
    local cfg = getgenv().zeusx_cfg
    if not inst or not inst.Parent then return false end
    if inst:IsA("Terrain") then return cfg.Wallhack.ClearTerrain end
    if inst:IsA("BasePart") then
        if isCharacterPart(inst) then return false end
        if inst.Name == "Baseplate" and not cfg.Wallhack.ClearDecor then return false end
        return true
    end
    return false
end

local function renderChamsOnly()
    local cfg = getgenv().zeusx_cfg
    if not whFolder or not whFolder.Parent then
        whFolder = Instance.new("Folder")
        whFolder.Name = "zeusx_wallhack"
        whFolder.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end
    local active = {}
    for _, m in ipairs(H.getTargets()) do
        if H.isAlive(m) and not H.shouldIgnore(m, {
            StrictTeam = cfg.ESP.StrictTeam,
            FriendCheck = cfg.ESP.FriendCheck,
            ShowTeammates = cfg.ESP.ShowTeammates,
        }) then
            active[m] = true
            local hl = whFolder:FindFirstChild(m.Name)
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = m.Name
                hl.Parent = whFolder
            end
            hl.Adornee = m
            hl.FillColor = cfg.Wallhack.ChamsColor
            hl.FillTransparency = cfg.Wallhack.ChamsFill
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        end
    end
    for _, h in ipairs(whFolder:GetChildren()) do
        if not active[h.Name] then
            h.Adornee = nil
            h:Destroy()
        end
    end
end

local function applyWallsTransparent()
    local cfg = getgenv().zeusx_cfg
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if shouldHideForWallhack(obj) then
            if whHidden[obj] == nil then whHidden[obj] = obj.LocalTransparencyModifier end
            obj.LocalTransparencyModifier = 1 - cfg.Wallhack.Transparent
        end
    end
end

local function restoreWallsTransparent()
    for obj, orig in pairs(whHidden) do
        if obj and obj.Parent then
            pcall(function() obj.LocalTransparencyModifier = orig end)
        end
    end
    whHidden = {}
end

local function applyFullClear()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if shouldHideForWallhack(obj) then
            if whHidden[obj] == nil then whHidden[obj] = obj.Transparency end
            if whHiddenCanCollide[obj] == nil then whHiddenCanCollide[obj] = obj.CanCollide end
            pcall(function()
                obj.Transparency = 1
                obj.CanCollide = false
            end)
        end
    end
end

local function restoreFullClear()
    for obj, orig in pairs(whHidden) do
        if obj and obj.Parent then
            pcall(function() obj.Transparency = orig end)
        end
    end
    for obj, orig in pairs(whHiddenCanCollide) do
        if obj and obj.Parent then
            pcall(function() obj.CanCollide = orig end)
        end
    end
    whHidden = {}
    whHiddenCanCollide = {}
end

local function disconnectWhConn()
    if whConn then whConn:Disconnect(); whConn = nil end
end

local function updateWallhack()
    local cfg = getgenv().zeusx_cfg
    if not cfg.Wallhack.Enabled then
        if whActive then
            disconnectWhConn()
            if whLastMode == "walls-transparent" then restoreWallsTransparent()
            elseif whLastMode == "full-clear" then restoreFullClear() end
            if whFolder then
                for _, h in ipairs(whFolder:GetChildren()) do h:Destroy() end
            end
            whActive = false; whLastMode = nil; whAppliedOnce = false
        end
        return
    end
    local mode = cfg.Wallhack.Mode
    if whActive and whLastMode ~= mode then
        disconnectWhConn()
        if whLastMode == "walls-transparent" then restoreWallsTransparent()
        elseif whLastMode == "full-clear" then restoreFullClear() end
        if whFolder then
            for _, h in ipairs(whFolder:GetChildren()) do h:Destroy() end
        end
        whAppliedOnce = false
    end
    if mode == "chams-only" then
        renderChamsOnly()
        whActive = true
        whLastMode = mode
        return
    end
    if not whAppliedOnce then
        if mode == "walls-transparent" then applyWallsTransparent()
        elseif mode == "full-clear" then applyFullClear() end
        whAppliedOnce = true
        whActive = true
        whLastMode = mode
        disconnectWhConn()
        whConn = Workspace.DescendantAdded:Connect(function(obj)
            if not getgenv().zeusx_cfg.Wallhack.Enabled then return end
            if not shouldHideForWallhack(obj) then return end
            task.defer(function()
                if not obj or not obj.Parent then return end
                if mode == "walls-transparent" then
                    if whHidden[obj] == nil then whHidden[obj] = obj.LocalTransparencyModifier end
                    pcall(function()
                        obj.LocalTransparencyModifier = 1 - getgenv().zeusx_cfg.Wallhack.Transparent
                    end)
                elseif mode == "full-clear" then
                    if whHidden[obj] == nil then whHidden[obj] = obj.Transparency end
                    if whHiddenCanCollide[obj] == nil then whHiddenCanCollide[obj] = obj.CanCollide end
                    pcall(function()
                        obj.Transparency = 1
                        obj.CanCollide = false
                    end)
                end
            end)
        end)
    end
end

local noclipApplied = false

local function applyNoclipToPart(part)
    if not part or not part.Parent then return end
    pcall(function()
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
    end)
end

local function updateNoclip()
    local cfg = getgenv().zeusx_cfg
    if not cfg.Noclip.Enabled then
        if noclipApplied then
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        pcall(function()
                            part.CanCollide = true
                            part.CanQuery = true
                            part.CanTouch = true
                        end)
                    end
                end
            end
            noclipApplied = false
        end
        return
    end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then applyNoclipToPart(part) end
    end
    if cfg.Noclip.IncludeHRP then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then applyNoclipToPart(hrp) end
    end
    noclipApplied = true
end

local flyActive = false
local flyBodyVelocity = nil
local flyBodyGyro = nil

local function stopFly()
    if flyBodyVelocity then flyBodyVelocity:Destroy(); flyBodyVelocity = nil end
    if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.PlatformStand = false end) end
    end
    flyActive = false
end

local function startFly()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    if not flyBodyVelocity then
        flyBodyVelocity = Instance.new("BodyVelocity")
        flyBodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyBodyVelocity.Velocity = Vector3.zero
        flyBodyVelocity.Parent = hrp
    end
    if not flyBodyGyro then
        flyBodyGyro = Instance.new("BodyGyro")
        flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        flyBodyGyro.P = 3000
        flyBodyGyro.D = 50
        flyBodyGyro.CFrame = hrp.CFrame
        flyBodyGyro.Parent = hrp
    end
    pcall(function() hum.PlatformStand = true end)
    flyActive = true
end

local function updateFly()
    local cfg = getgenv().zeusx_cfg
    if not cfg.Fly.Enabled then
        if flyActive then stopFly() end
        return
    end
    if not flyActive then startFly() end
    if not flyActive then return end
    local char = LocalPlayer.Character
    if not char then stopFly(); return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then stopFly(); return end

    local camCF = Camera.CFrame
    local move = Vector3.zero
    if cfg.Fly.Mode == "hover" then
        if UIS:IsKeyDown(Enum.KeyCode.W) then move += camCF.LookVector * 0.3 end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move -= camCF.LookVector * 0.3 end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) * 0.5 end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) * 0.5 end
        move = move * cfg.Fly.Speed
    elseif cfg.Fly.Mode == "cruise" then
        if UIS:IsKeyDown(Enum.KeyCode.W) then move += camCF.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move -= camCF.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move += camCF.RightVector end
        if move.Magnitude > 0 then move = move.Unit * cfg.Fly.Speed * 1.5 end
    else
        if UIS:IsKeyDown(Enum.KeyCode.W) then move += camCF.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move -= camCF.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move -= camCF.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move += camCF.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
        if move.Magnitude > 0 then move = move.Unit * cfg.Fly.Speed end
    end
    if flyBodyVelocity then flyBodyVelocity.Velocity = move end
    if flyBodyGyro then
        flyBodyGyro.CFrame = CFrame.new(hrp.Position, hrp.Position + camCF.LookVector)
    end
end

UIS.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    local cfg = getgenv().zeusx_cfg
    if i.KeyCode == cfg.Noclip.Key then
        cfg.Noclip.Enabled = not cfg.Noclip.Enabled
        getgenv().zeusx_log("noclip", tostring(cfg.Noclip.Enabled))
    end
    if i.KeyCode == cfg.Fly.Key then
        cfg.Fly.Enabled = not cfg.Fly.Enabled
        getgenv().zeusx_log("fly", tostring(cfg.Fly.Enabled))
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if getgenv().zeusx_cfg.Noclip.Enabled then updateNoclip() end
end)

getgenv().zeusx_updateWallhack = updateWallhack
getgenv().zeusx_updateNoclip   = updateNoclip
getgenv().zeusx_updateFly      = updateFly
getgenv().zeusx_log("part", "8/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 9/16 — MOVE
-- ============================================================

local Players     = game:GetService("Players")
local Workspace   = game:GetService("Workspace")
local UIS         = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local longJumpQueued = false

UIS.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    local cfg = getgenv().zeusx_cfg
    if cfg.Move.LongJump and i.KeyCode == cfg.Move.LongJumpKey then
        longJumpQueued = true
    end
end)

local function updateMove()
    local cfg = getgenv().zeusx_cfg
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    if longJumpQueued and hum.FloorMaterial ~= Enum.Material.Air then
        local vel = hrp.AssemblyLinearVelocity or hrp.Velocity
        local horiz = Vector3.new(vel.X, 0, vel.Z)
        if horiz.Magnitude < 1 then
            horiz = hum.MoveDirection * 20
        end
        hrp.AssemblyLinearVelocity = horiz.Unit * cfg.Move.LongJumpPower + Vector3.new(0, 50, 0)
        longJumpQueued = false
    end

    if cfg.Move.AntiFall then
        local vel = hrp.AssemblyLinearVelocity or hrp.Velocity
        if vel.Y < -cfg.Move.AntiFallThreshold then
            hrp.AssemblyLinearVelocity = Vector3.new(vel.X, -cfg.Move.AntiFallThreshold, vel.Z)
        end
    end

    if cfg.Move.AutoClimb then
        if UIS:IsKeyDown(Enum.KeyCode.W) then
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            rayParams.FilterDescendantsInstances = { char }
            local origin = hrp.Position
            local direction = hrp.CFrame.LookVector * 3 + Vector3.new(0, -1, 0)
            local hit = Workspace:Raycast(origin, direction, rayParams)
            if hit and hit.Instance then
                local height = hrp.Position.Y - hit.Position.Y
                if height > 1 and height < cfg.Move.AutoClimbHeight then
                    hrp.CFrame = hrp.CFrame + Vector3.new(0, 1.5, 0)
                end
            end
        end
    end
end

getgenv().zeusx_updateMove = updateMove
getgenv().zeusx_log("part", "9/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 10/16 — HUD
-- ============================================================

local Players      = game:GetService("Players")
local CoreGui      = game:GetService("CoreGui")
local SoundService = game:GetService("SoundService")
local Stats        = game:GetService("Stats")
local LocalPlayer  = Players.LocalPlayer

local function hudCfg() return getgenv().zeusx_cfg.Misc end

getgenv().zeusx_playHitsound = function()
    local cfg = hudCfg()
    if not cfg.Hitsound then return end
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://6042053626"
        s.Volume = cfg.HitsoundVolume
        s.Parent = SoundService
        s:Play()
        task.delay(2, function() if s and s.Parent then s:Destroy() end end)
    end)
end

local notifyGui, notifyContainer

local function initNotify()
    if notifyGui and notifyGui.Parent then return end
    local parent = (gethui and gethui()) or CoreGui
    notifyGui = Instance.new("ScreenGui")
    notifyGui.Name = "zeusx_killnotify"
    notifyGui.ResetOnSpawn = false
    notifyGui.IgnoreGuiInset = true
    notifyGui.DisplayOrder = 5000
    notifyGui.Parent = parent
    notifyContainer = Instance.new("Frame")
    notifyContainer.Size = UDim2.new(0, 240, 1, -40)
    notifyContainer.Position = UDim2.new(1, -260, 0, 20)
    notifyContainer.BackgroundTransparency = 1
    notifyContainer.Parent = notifyGui
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.VerticalAlignment = Enum.VerticalAlignment.Top
    layout.Parent = notifyContainer
end

getgenv().zeusx_pushNotify = function(text, color)
    initNotify()
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 40)
    frame.BackgroundColor3 = color or Color3.fromRGB(60, 25, 32)
    frame.BackgroundTransparency = 0.15
    frame.BorderSizePixel = 0
    frame.Parent = notifyContainer
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(220, 150, 255)
    s.Thickness = 1
    s.Transparency = 0.5
    s.Parent = frame
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    local Tween = game:GetService("TweenService")
    Tween:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { BackgroundTransparency = 0.15 }):Play()
    task.delay(3, function()
        if not frame.Parent then return end
        Tween:Create(frame, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
        Tween:Create(lbl, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
        task.wait(0.5)
        if frame then frame:Destroy() end
    end)
end

local killstreak = 0
local tracked = {}

task.spawn(function()
    while task.wait(0.5) do
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hum and not tracked[hum] then
                    tracked[hum] = true
                    hum.Died:Connect(function()
                        if not hudCfg().KillNotify then return end
                        local creator = hum:FindFirstChild("creator")
                        if creator and creator.Value == LocalPlayer then
                            killstreak += 1
                            getgenv().zeusx_pushNotify("☠ " .. p.Name .. " · streak " .. killstreak, Color3.fromRGB(80, 40, 120))
                            if hudCfg().Hitsound then getgenv().zeusx_playHitsound() end
                            if getgenv().zeusx_markKilled then getgenv().zeusx_markKilled(p.Character) end
                        else
                            getgenv().zeusx_pushNotify("☠ " .. p.Name, Color3.fromRGB(60, 30, 40))
                        end
                    end)
                end
            end
        end
        local myChar = LocalPlayer.Character
        if myChar then
            local myHum = myChar:FindFirstChildOfClass("Humanoid")
            if myHum and not tracked[myHum] then
                tracked[myHum] = true
                myHum.Died:Connect(function()
                    killstreak = 0
                    if hudCfg().KillNotify then
                        getgenv().zeusx_pushNotify("💀 killed · streak reset", Color3.fromRGB(140, 40, 60))
                    end
                end)
            end
        end
    end
end)

local fpsGui, fpsLbl
local frameCount = 0
local lastFpsTick = tick()

local function renderFps()
    local cfg = hudCfg()
    if not cfg.FpsMonitor and not cfg.PingMonitor then
        if fpsGui then fpsGui.Enabled = false end
        return
    end
    local parent = (gethui and gethui()) or CoreGui
    if not fpsGui or not fpsGui.Parent then
        fpsGui = Instance.new("ScreenGui")
        fpsGui.Name = "zeusx_fps"
        fpsGui.ResetOnSpawn = false
        fpsGui.IgnoreGuiInset = true
        fpsGui.DisplayOrder = 4990
        fpsGui.Parent = parent
        fpsLbl = Instance.new("TextLabel")
        fpsLbl.Size = UDim2.new(0, 260, 0, 26)
        fpsLbl.Position = UDim2.new(0, 12, 0, 46)
        fpsLbl.BackgroundColor3 = Color3.fromRGB(20, 14, 30)
        fpsLbl.BackgroundTransparency = 0.4
        fpsLbl.BorderSizePixel = 0
        fpsLbl.TextColor3 = Color3.fromRGB(180, 140, 255)
        fpsLbl.Font = Enum.Font.GothamBold
        fpsLbl.TextSize = 12
        fpsLbl.TextXAlignment = Enum.TextXAlignment.Left
        fpsLbl.Parent = fpsGui
        Instance.new("UICorner", fpsLbl).CornerRadius = UDim.new(0, 6)
    end
    fpsGui.Enabled = true
    frameCount += 1
    local now = tick()
    if now - lastFpsTick >= 1 then
        local fps = math.floor(frameCount / (now - lastFpsTick))
        local parts = {}
        if cfg.FpsMonitor then table.insert(parts, "FPS " .. fps) end
        if cfg.PingMonitor then
            local ping = "?"
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            table.insert(parts, "PING " .. ping .. "ms")
        end
        fpsLbl.Text = "  " .. table.concat(parts, "  ·  ")
        frameCount = 0
        lastFpsTick = now
    end
end

local streakGui, streakLbl

local function renderStreak()
    local cfg = hudCfg()
    if not cfg.Killstreak or killstreak < 2 then
        if streakGui then streakGui.Enabled = false end
        return
    end
    local parent = (gethui and gethui()) or CoreGui
    if not streakGui or not streakGui.Parent then
        streakGui = Instance.new("ScreenGui")
        streakGui.Name = "zeusx_streak"
        streakGui.ResetOnSpawn = false
        streakGui.IgnoreGuiInset = true
        streakGui.DisplayOrder = 5010
        streakGui.Parent = parent
        streakLbl = Instance.new("TextLabel")
        streakLbl.Size = UDim2.new(0, 220, 0, 34)
        streakLbl.Position = UDim2.new(0.5, -110, 0, 12)
        streakLbl.BackgroundColor3 = Color3.fromRGB(120, 60, 180)
        streakLbl.BackgroundTransparency = 0.2
        streakLbl.BorderSizePixel = 0
        streakLbl.TextColor3 = Color3.fromRGB(255, 220, 255)
        streakLbl.Font = Enum.Font.GothamBlack
        streakLbl.TextSize = 18
        streakLbl.Parent = streakGui
        Instance.new("UICorner", streakLbl).CornerRadius = UDim.new(0, 10)
        local s = Instance.new("UIStroke")
        s.Color = Color3.fromRGB(220, 150, 255)
        s.Thickness = 1.5
        s.Parent = streakLbl
    end
    streakGui.Enabled = true
    streakLbl.Text = "🔥 STREAK x" .. killstreak
    if killstreak >= 10 then streakLbl.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    elseif killstreak >= 5 then streakLbl.BackgroundColor3 = Color3.fromRGB(160, 80, 40)
    else streakLbl.BackgroundColor3 = Color3.fromRGB(120, 60, 180) end
end

local chGui, chV, chH, chDot

local function renderCrosshair()
    local cfg = hudCfg()
    if not cfg.CustomCrosshair then
        if chGui then chGui.Enabled = false end
        return
    end
    local parent = (gethui and gethui()) or CoreGui
    if not chGui or not chGui.Parent then
        chGui = Instance.new("ScreenGui")
        chGui.Name = "zeusx_crosshair"
        chGui.ResetOnSpawn = false
        chGui.IgnoreGuiInset = true
        chGui.DisplayOrder = 5020
        chGui.Parent = parent
        chV = Instance.new("Frame"); chV.BorderSizePixel = 0
        chV.AnchorPoint = Vector2.new(0.5, 0.5)
        chV.Position = UDim2.new(0.5, 0, 0.5, 0)
        chV.Parent = chGui
        chH = Instance.new("Frame"); chH.BorderSizePixel = 0
        chH.AnchorPoint = Vector2.new(0.5, 0.5)
        chH.Position = UDim2.new(0.5, 0, 0.5, 0)
        chH.Parent = chGui
        chDot = Instance.new("Frame"); chDot.BorderSizePixel = 0
        chDot.AnchorPoint = Vector2.new(0.5, 0.5)
        chDot.Position = UDim2.new(0.5, 0, 0.5, 0)
        chDot.Size = UDim2.new(0, 2, 0, 2)
        chDot.Parent = chGui
        Instance.new("UICorner", chDot).CornerRadius = UDim.new(1, 0)
    end
    chGui.Enabled = true
    local sz = cfg.CrosshairSize
    local th = cfg.CrosshairThickness
    chV.Size = UDim2.new(0, th, 0, sz); chV.BackgroundColor3 = cfg.CrosshairColor
    chH.Size = UDim2.new(0, sz, 0, th); chH.BackgroundColor3 = cfg.CrosshairColor
    chDot.BackgroundColor3 = cfg.CrosshairColor
end

local kickGui, kickShown = nil, false

getgenv().zeusx_disableAll = getgenv().zeusx_disableAll or function()
    local cfg = getgenv().zeusx_cfg
    if not cfg then return end
    cfg.Aim.Enabled = false
    cfg.Silent.Enabled = false
    cfg.Trigger.Enabled = false
    cfg.ESP.Enabled = false
    cfg.Wallhack.Enabled = false
    cfg.Noclip.Enabled = false
    cfg.Fly.Enabled = false
    cfg.Move.LongJump = false
    cfg.Move.AntiFall = false
    cfg.Move.AutoClimb = false
    getgenv().zeusx_log("disableAll", "all features off")
end

local function showKickWarning(msg)
    if kickShown then return end
    kickShown = true
    local parent = (gethui and gethui()) or CoreGui
    kickGui = Instance.new("ScreenGui")
    kickGui.Name = "zeusx_kickwarn"
    kickGui.ResetOnSpawn = false
    kickGui.IgnoreGuiInset = true
    kickGui.DisplayOrder = 9999
    kickGui.Parent = parent
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.4
    frame.BorderSizePixel = 0
    frame.Parent = kickGui
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 400, 0, 200)
    card.Position = UDim2.new(0.5, -200, 0.5, -100)
    card.BackgroundColor3 = Color3.fromRGB(140, 30, 30)
    card.BorderSizePixel = 0
    card.Parent = frame
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 16)
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -40, 0, 40)
    t.Position = UDim2.new(0, 20, 0, 20)
    t.BackgroundTransparency = 1
    t.Text = "⚠ KICK WARNING"
    t.TextColor3 = Color3.fromRGB(255, 255, 255)
    t.Font = Enum.Font.GothamBlack
    t.TextSize = 24
    t.Parent = card
    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(1, -40, 0, 100)
    b.Position = UDim2.new(0, 20, 0, 70)
    b.BackgroundTransparency = 1
    b.Text = msg .. "\n\nВсе функции выключены."
    b.TextColor3 = Color3.fromRGB(255, 220, 220)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.TextWrapped = true
    b.Parent = card
end

pcall(function()
    game:GetService("LogService").MessageOut:Connect(function(msg, msgType)
        if not getgenv().zeusx_cfg.Anti.KickWarning then return end
        local lower = string.lower(msg)
        if string.find(lower, "kick") or string.find(lower, "banned") or string.find(lower, "detected") then
            getgenv().zeusx_disableAll()
            showKickWarning(msg)
        end
    end)
end)

getgenv().zeusx_renderFps = renderFps
getgenv().zeusx_renderStreak = renderStreak
getgenv().zeusx_renderCrosshair = renderCrosshair
getgenv().zeusx_log("part", "10/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 11/16 — MENU CREATE
-- ============================================================

local UIS          = game:GetService("UserInputService")
local CoreGui      = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local Camera       = game:GetService("Workspace").CurrentCamera

local A = {
    bg = Color3.fromRGB(18, 12, 28),
    panel = Color3.fromRGB(38, 28, 58),
    accent = Color3.fromRGB(180, 130, 255),
    accentD = Color3.fromRGB(110, 70, 190),
    text = Color3.fromRGB(235, 225, 250),
    textDim = Color3.fromRGB(170, 155, 200),
}

local function tweenQuad(o, t, p)
    TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p):Play()
end

getgenv().zeusx_searchIndex = getgenv().zeusx_searchIndex or {}
getgenv().zeusx_addSearch = function(name, tab, buildFn)
    table.insert(getgenv().zeusx_searchIndex, { name = name, tab = tab, build = buildFn })
end

getgenv().zeusx_create_menu = function()
    local parent = (gethui and gethui()) or CoreGui
    if getgenv().zeusx_menu and getgenv().zeusx_menu.Parent then
        getgenv().zeusx_menu:Destroy()
    end
    if getgenv().zeusx_dock then
        getgenv().zeusx_dock:Destroy()
        getgenv().zeusx_dock = nil
    end

    local vp = Camera.ViewportSize
    local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
    local compact = getgenv().zeusx_cfg.Misc.CompactMode
    local winW = isMobile and math.floor(vp.X * 0.94) or math.min(compact and 600 or 720, math.floor(vp.X * 0.72))
    local winH = isMobile and math.floor(vp.Y * 0.80) or math.min(compact and 520 or 640, math.floor(vp.Y * 0.84))
    if winW < 320 then winW = 320 end
    if winH < 420 then winH = 420 end

    local HEADER_H = 44
    local TABS_H = 38

    local sg = Instance.new("ScreenGui")
    sg.Name = "zeusx_menu_root"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999
    sg.Parent = parent
    getgenv().zeusx_menu = sg

    local win = Instance.new("Frame")
    win.Size = UDim2.new(0, winW, 0, winH)
    win.Position = UDim2.new(0.5, -math.floor(winW / 2), 0.5, -math.floor(winH / 2))
    win.BackgroundColor3 = A.bg
    win.BackgroundTransparency = 0.22
    win.BorderSizePixel = 0
    win.Active = true
    win.Draggable = true
    win.ClipsDescendants = true
    win.Visible = true
    win.Parent = sg

    Instance.new("UICorner", win).CornerRadius = UDim.new(0, 16)
    local ws = Instance.new("UIStroke")
    ws.Color = A.accent
    ws.Thickness = 1.4
    ws.Transparency = 0.25
    ws.Parent = win

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, HEADER_H)
    bar.BackgroundTransparency = 1
    bar.Parent = win

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -300, 1, 0)
    title.Position = UDim2.new(0, 16, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Zeus-X Lite v3.4"
    title.TextColor3 = A.accent
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = bar

    local function iconBtn(xo, txt, bgc, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 30, 0, 30)
        b.Position = UDim2.new(1, xo, 0, 7)
        b.BackgroundColor3 = bgc
        b.Text = txt
        b.TextColor3 = A.textDim
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Parent = bar
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local function toggleDock()
        win.Visible = false
        if not getgenv().zeusx_dock then
            local dock = Instance.new("TextButton")
            dock.Name = "zeusx_dock"
            dock.Size = UDim2.new(0, 48, 0, 48)
            dock.Position = UDim2.new(0, 18, 0.5, -24)
            dock.BackgroundColor3 = A.accentD
            dock.BackgroundTransparency = 0.1
            dock.Text = "Z"
            dock.TextColor3 = Color3.fromRGB(255, 255, 255)
            dock.Font = Enum.Font.GothamBlack
            dock.TextSize = 20
            dock.BorderSizePixel = 0
            dock.Parent = sg
            Instance.new("UICorner", dock).CornerRadius = UDim.new(1, 0)
            local st = Instance.new("UIStroke")
            st.Color = A.accent
            st.Thickness = 1.5
            st.Transparency = 0.25
            st.Parent = dock
            dock.MouseButton1Click:Connect(function()
                win.Visible = true
                dock:Destroy()
                getgenv().zeusx_dock = nil
            end)
            getgenv().zeusx_dock = dock
        end
    end

    iconBtn(-212, "🔍", A.panel, function() if getgenv().zeusx_openSearch then getgenv().zeusx_openSearch() end end)
    iconBtn(-176, "⌨", A.panel, function() if getgenv().zeusx_openKeybinds then getgenv().zeusx_openKeybinds() end end)
    iconBtn(-140, "💾", A.panel, function()
        local ok = getgenv().zeusx_saveConfig(getgenv().zeusx_cfg.Misc.AutoSaveSlot)
        if getgenv().zeusx_pushNotify then
            getgenv().zeusx_pushNotify(ok and "config saved" or "save failed", Color3.fromRGB(60, 120, 60))
        end
    end)
    iconBtn(-104, "📂", A.panel, function()
        local ok = getgenv().zeusx_loadConfig(getgenv().zeusx_cfg.Misc.AutoSaveSlot)
        if getgenv().zeusx_pushNotify then
            getgenv().zeusx_pushNotify(ok and "config loaded" or "load failed", Color3.fromRGB(60, 120, 60))
        end
    end)
    iconBtn(-68, "—", Color3.fromRGB(40, 30, 60), toggleDock)
    iconBtn(-32, "×", Color3.fromRGB(60, 25, 32), function()
        sg:Destroy()
        getgenv().zeusx_menu = nil
        if getgenv().zeusx_dock then
            getgenv().zeusx_dock:Destroy()
            getgenv().zeusx_dock = nil
        end
    end)

    local tabBar = Instance.new("ScrollingFrame")
    tabBar.Size = UDim2.new(1, -16, 0, TABS_H)
    tabBar.Position = UDim2.new(0, 8, 0, HEADER_H + 4)
    tabBar.BackgroundTransparency = 1
    tabBar.BorderSizePixel = 0
    tabBar.ScrollBarThickness = 3
    tabBar.ScrollBarImageColor3 = A.accent
    tabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    tabBar.ScrollingDirection = Enum.ScrollingDirection.X
    tabBar.Parent = win

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.Parent = tabBar

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -16, 1, -(HEADER_H + TABS_H + 12))
    content.Position = UDim2.new(0, 8, 0, HEADER_H + TABS_H + 8)
    content.BackgroundTransparency = 1
    content.ClipsDescendants = true
    content.Parent = win

    getgenv().zeusx_menu_ctx = {
        sg = sg, win = win, bar = bar, tabBar = tabBar, tabLayout = tabLayout,
        content = content, A = A, tweenQuad = tweenQuad,
        HEADER_H = HEADER_H, TABS_H = TABS_H, winW = winW, winH = winH,
        tabs = {}, activeTab = nil,
        setActiveTab = nil,
        addTab = nil,
    }

    getgenv().zeusx_log("menu", "created")
end

getgenv().zeusx_log("part", "11/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 12/16 — TABS + PANELS
-- ============================================================

local ctx = getgenv().zeusx_menu_ctx
if not ctx then
    getgenv().zeusx_log("FATAL", "part 12/16: menu ctx missing — call zeusx_create_menu first")
    return
end

local A = ctx.A
local tweenQuad = ctx.tweenQuad
local tabBar = ctx.tabBar
local tabLayout = ctx.tabLayout
local content = ctx.content
local win = ctx.win
local sg = ctx.sg

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, 0, 1, 0)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.ScrollBarImageColor3 = A.accent
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Parent = content

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.Parent = scroll

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 4)
pad.PaddingLeft = UDim.new(0, 4)
pad.PaddingRight = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 14)
pad.Parent = scroll

local function section(t)
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, -10, 0, 22)
    h.BackgroundTransparency = 1
    h.Text = "  " .. t
    h.TextColor3 = A.accent
    h.Font = Enum.Font.GothamBold
    h.TextSize = 12
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Parent = scroll
    return h
end

local function toggle(label, get, set)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 36)
    row.BackgroundColor3 = A.panel
    row.BackgroundTransparency = 0.55
    row.BorderSizePixel = 0
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -80, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = A.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 46, 0, 24)
    sw.Position = UDim2.new(1, -58, 0.5, -12)
    sw.BackgroundColor3 = get() and A.accentD or Color3.fromRGB(45, 35, 65)
    sw.BorderSizePixel = 0
    sw.Parent = row
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.Position = get() and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)
    knob.BackgroundColor3 = get() and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 190)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local click = Instance.new("TextButton")
    click.Size = UDim2.new(1, 0, 1, 0)
    click.BackgroundTransparency = 1
    click.Text = ""
    click.AutoButtonColor = false
    click.Parent = row
    click.MouseButton1Click:Connect(function()
        local nv = not get()
        set(nv)
        tweenQuad(sw, 0.2, { BackgroundColor3 = nv and A.accentD or Color3.fromRGB(45, 35, 65) })
        tweenQuad(knob, 0.2, {
            Position = nv and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10),
            BackgroundColor3 = nv and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 190),
        })
    end)
    return row, click
end

local function slider(label, minV, maxV, get, set, fmt)
    fmt = fmt or "%d"
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 50)
    row.BackgroundColor3 = A.panel
    row.BackgroundTransparency = 0.55
    row.BorderSizePixel = 0
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -120, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = A.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local valueLbl = Instance.new("TextLabel")
    valueLbl.Size = UDim2.new(0, 70, 0, 20)
    valueLbl.Position = UDim2.new(1, -82, 0, 6)
    valueLbl.BackgroundTransparency = 1
    valueLbl.Text = string.format(fmt, get())
    valueLbl.TextColor3 = A.textDim
    valueLbl.Font = Enum.Font.Gotham
    valueLbl.TextSize = 12
    valueLbl.TextXAlignment = Enum.TextXAlignment.Right
    valueLbl.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 6)
    track.Position = UDim2.new(0, 12, 1, -16)
    track.BackgroundColor3 = Color3.fromRGB(30, 22, 48)
    track.BorderSizePixel = 0
    track.Parent = row
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = A.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function refresh()
        local v = get()
        local pct = math.clamp((v - minV) / (maxV - minV), 0, 1)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
        valueLbl.Text = string.format(fmt, v)
    end
    refresh()

    local dragging = false
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            local function upd()
                local m = game:GetService("UserInputService"):GetMouseLocation()
                local rel = math.clamp((m.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                set(minV + (maxV - minV) * rel)
                refresh()
            end
            upd()
            local c1 = game:GetService("UserInputService").InputChanged:Connect(function(ii)
                if dragging and (ii.UserInputType == Enum.UserInputType.MouseMovement or ii.UserInputType == Enum.UserInputType.Touch) then
                    upd()
                end
            end)
            local c2 = game:GetService("UserInputService").InputEnded:Connect(function(ii)
                if ii.UserInputType == Enum.UserInputType.MouseButton1 or ii.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                    c1:Disconnect()
                    c2:Disconnect()
                end
            end)
        end
    end)
    return row
end

local function dropdown(label, options, get, set)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 40)
    row.BackgroundColor3 = A.panel
    row.BackgroundTransparency = 0.55
    row.BorderSizePixel = 0
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 160, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = A.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 140, 0, 26)
    btn.Position = UDim2.new(1, -152, 0.5, -13)
    btn.BackgroundColor3 = Color3.fromRGB(52, 38, 80)
    btn.BackgroundTransparency = 0.2
    btn.Text = tostring(get())
    btn.TextColor3 = A.accent
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local idx = table.find(options, get()) or 1
    btn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        local v = options[idx]
        set(v)
        btn.Text = tostring(v)
    end)
    return row
end

local function keybindBtn(label, get, set)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -10, 0, 40)
    row.BackgroundColor3 = A.panel
    row.BackgroundTransparency = 0.55
    row.BorderSizePixel = 0
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 160, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = A.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 140, 0, 26)
    btn.Position = UDim2.new(1, -152, 0.5, -13)
    btn.BackgroundColor3 = Color3.fromRGB(52, 38, 80)
    btn.BackgroundTransparency = 0.2
    btn.Text = tostring(get())
    btn.TextColor3 = A.accent
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        btn.Text = "нажми..."
        local conn
        conn = UIS.InputBegan:Connect(function(i, gpe)
            if gpe then return end
            if conn then conn:Disconnect() end
            local newKey = i.KeyCode ~= Enum.KeyCode.Unknown and i.KeyCode or i.UserInputType
            set(newKey)
            btn.Text = tostring(newKey)
        end)
    end)
    return row
end

local function addTab(name, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 28)
    btn.BackgroundColor3 = A.panel
    btn.BackgroundTransparency = 0.3
    btn.Text = name
    btn.TextColor3 = A.textDim
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.LayoutOrder = order or 1
    btn.Parent = tabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

    btn.MouseButton1Click:Connect(function()
        if ctx.setActiveTab then ctx.setActiveTab(name) end
    end)
    ctx.tabs[name] = { btn = btn }
    return btn
end

local function setActiveTab(name)
    for n, t in pairs(ctx.tabs) do
        t.btn.BackgroundColor3 = A.panel
        t.btn.BackgroundTransparency = 0.3
        t.btn.TextColor3 = A.textDim
    end
    local tab = ctx.tabs[name]
    if tab then
        tab.btn.BackgroundColor3 = A.accentD
        tab.btn.BackgroundTransparency = 0.1
        tab.btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    ctx.activeTab = name
    if getgenv().zeusx_build_tab then
        getgenv().zeusx_build_tab(name)
    end
end

ctx.addTab = addTab
ctx.setActiveTab = setActiveTab

local tabs = {
    { name = "Aim", order = 1 },
    { name = "ESP", order = 2 },
    { name = "Visual", order = 3 },
    { name = "Movement", order = 4 },
    { name = "Misc", order = 5 },
    { name = "Config", order = 6 },
}

for _, t in ipairs(tabs) do
    addTab(t.name, t.order)
end

getgenv().zeusx_builders = {
    section = section,
    toggle = toggle,
    slider = slider,
    dropdown = dropdown,
    keybindBtn = keybindBtn,
}

getgenv().zeusx_build_tab = function(name)
    for _, c in ipairs(scroll:GetChildren()) do
        if c:IsA("Frame") or c:IsA("TextLabel") then
            if c:IsA("Frame") then
                if c:FindFirstChild("UIListLayout") then
                    c:Destroy()
                end
            end
        end
    end
    for _, c in ipairs(scroll:GetChildren()) do
        if c:IsA("Frame") then
            if c:FindFirstChildOfClass("UIListLayout") == nil then
                if c:FindFirstChild("UIListLayout") == nil then
                    c:Destroy()
                end
            end
        else
            if c:IsA("TextLabel") then c:Destroy() end
        end
    end
    if not listLayout then
        listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 6)
        listLayout.Parent = scroll
    end
    local cfg = getgenv().zeusx_cfg
    local b = getgenv().zeusx_builders
    if name == "Aim" then
        b.section("AIMBOT")
        b.toggle("Aim Enabled", function() return cfg.Aim.Enabled end, function(v) cfg.Aim.Enabled = v end)
        b.slider("FOV", 20, 400, function() return cfg.Aim.FOV end, function(v) cfg.Aim.FOV = math.floor(v) end, "%d")
        b.slider("Smooth", 0.05, 1, function() return cfg.Aim.Smooth end, function(v) cfg.Aim.Smooth = v end, "%.2f")
        b.slider("Fast Smooth", 0.1, 1, function() return cfg.Aim.FastSmooth end, function(v) cfg.Aim.FastSmooth = v end, "%.2f")
        b.toggle("Visible Check", function() return cfg.Aim.Visible end, function(v) cfg.Aim.Visible = v end)
        b.toggle("Target Memory", function() return cfg.Aim.TargetMemory end, function(v) cfg.Aim.TargetMemory = v end)
        b.toggle("Prediction", function() return cfg.Aim.Prediction end, function(v) cfg.Aim.Prediction = v end)
        b.toggle("FOV Circle", function() return cfg.Aim.FovCircle end, function(v) cfg.Aim.FovCircle = v end)
        b.keybindBtn("Aim Key", function() return cfg.Aim.Key end, function(v) cfg.Aim.Key = v end)
        b.keybindBtn("Fast Key", function() return cfg.Aim.FastKey end, function(v) cfg.Aim.FastKey = v end)
        b.section("SILENT AIM")
        b.toggle("Silent Enabled", function() return cfg.Silent.Enabled end, function(v) cfg.Silent.Enabled = v end)
        b.slider("Hit Chance", 0, 100, function() return cfg.Silent.HitChance end, function(v) cfg.Silent.HitChance = math.floor(v) end, "%d%%")
        b.toggle("Require Visible", function() return cfg.Silent.RequireVisible end, function(v) cfg.Silent.RequireVisible = v end)
        b.toggle("Part Rotation", function() return cfg.Silent.PartRotation end, function(v) cfg.Silent.PartRotation = v end)
        b.section("TRIGGERBOT")
        b.toggle("Trigger Enabled", function() return cfg.Trigger.Enabled end, function(v) cfg.Trigger.Enabled = v end)
        b.toggle("Always On", function() return cfg.Trigger.AlwaysOn end, function(v) cfg.Trigger.AlwaysOn = v end)
        b.dropdown("Mode", {"esp-box", "hitbox", "pixel", "universal"}, function() return cfg.Trigger.Mode end, function(v) cfg.Trigger.Mode = v end)
        b.slider("Delay (ms)", 10, 500, function() return cfg.Trigger.Delay * 1000 end, function(v) cfg.Trigger.Delay = v / 1000 end, "%d")
        b.toggle("Wall Check", function() return cfg.Trigger.WallCheck end, function(v) cfg.Trigger.WallCheck = v end)
    elseif name == "ESP" then
        b.section("ESP MAIN")
        b.toggle("ESP Enabled", function() return cfg.ESP.Enabled end, function(v) cfg.ESP.Enabled = v end)
        b.toggle("Box", function() return cfg.ESP.Box end, function(v) cfg.ESP.Box = v end)
        b.toggle("Name", function() return cfg.ESP.Name end, function(v) cfg.ESP.Name = v end)
        b.toggle("Health", function() return cfg.ESP.Health end, function(v) cfg.ESP.Health = v end)
        b.toggle("Distance", function() return cfg.ESP.Distance end, function(v) cfg.ESP.Distance = v end)
        b.toggle("Tracer", function() return cfg.ESP.Tracer end, function(v) cfg.ESP.Tracer = v end)
        b.toggle("Head Dot", function() return cfg.ESP.HeadDot end, function(v) cfg.ESP.HeadDot = v end)
        b.toggle("Skeleton", function() return cfg.ESP.Skeleton end, function(v) cfg.ESP.Skeleton = v end)
        b.toggle("Chams", function() return cfg.ESP.Chams end, function(v) cfg.ESP.Chams = v end)
        b.toggle("Off Screen Arrows", function() return cfg.ESP.OffScreen end, function(v) cfg.ESP.OffScreen = v end)
        b.toggle("Distance Rings", function() return cfg.ESP.DistanceRings end, function(v) cfg.ESP.DistanceRings = v end)
        b.slider("Max Distance", 500, 5000, function() return cfg.ESP.MaxDist end, function(v) cfg.ESP.MaxDist = math.floor(v) end, "%d")
        b.dropdown("HP Format", {"hp", "hp_max", "pct"}, function() return cfg.ESP.HpFormat end, function(v) cfg.ESP.HpFormat = v end)
        b.dropdown("Tracer Style", {"top", "center", "bottom"}, function() return cfg.ESP.TracerStyle end, function(v) cfg.ESP.TracerStyle = v end)
    elseif name == "Visual" then
        b.section("WALLHACK")
        b.toggle("Wallhack Enabled", function() return cfg.Wallhack.Enabled end, function(v) cfg.Wallhack.Enabled = v end)
        b.dropdown("Mode", {"chams-only", "walls-transparent", "full-clear"}, function() return cfg.Wallhack.Mode end, function(v) cfg.Wallhack.Mode = v end)
        b.toggle("Clear Terrain", function() return cfg.Wallhack.ClearTerrain end, function(v) cfg.Wallhack.ClearTerrain = v end)
        b.section("HUD")
        b.toggle("Watermark", function() return cfg.Misc.Watermark end, function(v) cfg.Misc.Watermark = v end)
        b.toggle("Kill Notify", function() return cfg.Misc.KillNotify end, function(v) cfg.Misc.KillNotify = v end)
        b.toggle("Killstreak", function() return cfg.Misc.Killstreak end, function(v) cfg.Misc.Killstreak = v end)
        b.toggle("FPS Monitor", function() return cfg.Misc.FpsMonitor end, function(v) cfg.Misc.FpsMonitor = v end)
        b.toggle("Ping Monitor", function() return cfg.Misc.PingMonitor end, function(v) cfg.Misc.PingMonitor = v end)
        b.toggle("Custom Crosshair", function() return cfg.Misc.CustomCrosshair end, function(v) cfg.Misc.CustomCrosshair = v end)
        b.slider("Crosshair Size", 4, 40, function() return cfg.Misc.CrosshairSize end, function(v) cfg.Misc.CrosshairSize = math.floor(v) end, "%d")
        b.slider("Crosshair Thickness", 1, 6, function() return cfg.Misc.CrosshairThickness end, function(v) cfg.Misc.CrosshairThickness = math.floor(v) end, "%d")
    elseif name == "Movement" then
        b.section("NOCLIP")
        b.toggle("Noclip Enabled", function() return cfg.Noclip.Enabled end, function(v) cfg.Noclip.Enabled = v end)
        b.keybindBtn("Noclip Key", function() return cfg.Noclip.Key end, function(v) cfg.Noclip.Key = v end)
        b.section("FLY")
        b.toggle("Fly Enabled", function() return cfg.Fly.Enabled end, function(v) cfg.Fly.Enabled = v end)
        b.slider("Fly Speed", 10, 300, function() return cfg.Fly.Speed end, function(v) cfg.Fly.Speed = math.floor(v) end, "%d")
        b.dropdown("Fly Mode", {"normal", "hover", "cruise"}, function() return cfg.Fly.Mode end, function(v) cfg.Fly.Mode = v end)
        b.keybindBtn("Fly Key", function() return cfg.Fly.Key end, function(v) cfg.Fly.Key = v end)
        b.section("MOVE")
        b.toggle("Long Jump", function() return cfg.Move.LongJump end, function(v) cfg.Move.LongJump = v end)
        b.slider("Long Jump Power", 20, 300, function() return cfg.Move.LongJumpPower end, function(v) cfg.Move.LongJumpPower = math.floor(v) end, "%d")
        b.toggle("Anti Fall", function() return cfg.Move.AntiFall end, function(v) cfg.Move.AntiFall = v end)
        b.toggle("Auto Climb", function() return cfg.Move.AutoClimb end, function(v) cfg.Move.AutoClimb = v end)
    elseif name == "Misc" then
        b.section("ANTI")
        b.toggle("Fake Reaction", function() return cfg.Anti.FakeReaction end, function(v) cfg.Anti.FakeReaction = v end)
        b.slider("Miss Chance", 0, 100, function() return cfg.Anti.AimMissChance end, function(v) cfg.Anti.AimMissChance = math.floor(v) end, "%d%%")
        b.toggle("Kick Warning", function() return cfg.Anti.KickWarning end, function(v) cfg.Anti.KickWarning = v end)
        b.toggle("Suspicious Check", function() return cfg.Anti.SuspiciousCheck end, function(v) cfg.Anti.SuspiciousCheck = v end)
        b.section("TEAM")
        b.toggle("Strict Team (Aim)", function() return cfg.Aim.StrictTeam end, function(v) cfg.Aim.StrictTeam = v end)
        b.toggle("Friend Check (Aim)", function() return cfg.Aim.FriendCheck end, function(v) cfg.Aim.FriendCheck = v end)
        b.toggle("Show Teammates (ESP)", function() return cfg.ESP.ShowTeammates end, function(v) cfg.ESP.ShowTeammates = v end)

    elseif name == "Config" then
        b.section("CONFIG")
        b.toggle("Compact Mode", function() return cfg.Misc.CompactMode end, function(v) cfg.Misc.CompactMode = v end)
        b.toggle("Auto Save On Change", function() return cfg.Misc.SaveOnChange end, function(v) cfg.Misc.SaveOnChange = v end)
        b.dropdown("Save Slot", {"default", "legit", "rage", "visual"}, function() return cfg.Misc.AutoSaveSlot end, function(v) cfg.Misc.AutoSaveSlot = v end)
        b.keybindBtn("Panic Key", function() return cfg.Misc.PanicKey end, function(v) cfg.Misc.PanicKey = v end)

        local saveBtn = Instance.new("TextButton")
        saveBtn.Size = UDim2.new(1, -10, 0, 38)
        saveBtn.BackgroundColor3 = A.accentD
        saveBtn.BackgroundTransparency = 0.1
        saveBtn.Text = "💾 Сохранить"
        saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        saveBtn.Font = Enum.Font.GothamBold
        saveBtn.TextSize = 13
        saveBtn.BorderSizePixel = 0
        saveBtn.LayoutOrder = nextOrder()
        saveBtn.Parent = scroll
        Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 10)
        saveBtn.MouseButton1Click:Connect(function()
            local ok = getgenv().zeusx_saveConfig(cfg.Misc.AutoSaveSlot)
            if getgenv().zeusx_pushNotify then
                getgenv().zeusx_pushNotify(ok and "config saved" or "save failed", Color3.fromRGB(60, 120, 60))
            end
        end)

        local loadBtn = Instance.new("TextButton")
        loadBtn.Size = UDim2.new(1, -10, 0, 38)
        loadBtn.BackgroundColor3 = A.panel
        loadBtn.BackgroundTransparency = 0.3
        loadBtn.Text = "📂 Загрузить"
        loadBtn.TextColor3 = A.text
        loadBtn.Font = Enum.Font.GothamBold
        loadBtn.TextSize = 13
        loadBtn.BorderSizePixel = 0
        loadBtn.LayoutOrder = nextOrder()
        loadBtn.Parent = scroll
        Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 10)
        loadBtn.MouseButton1Click:Connect(function()
            local ok = getgenv().zeusx_loadConfig(cfg.Misc.AutoSaveSlot)
            if getgenv().zeusx_pushNotify then
                getgenv().zeusx_pushNotify(ok and "config loaded" or "load failed", Color3.fromRGB(60, 120, 60))
            end
        end)
    end
end

ctx.setActiveTab("Aim")

getgenv().zeusx_log("part", "12/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 13/16 — SEARCH + KEYBINDS
-- ============================================================

local UIS     = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

getgenv().zeusx_openSearch = function()
    local ctx = getgenv().zeusx_menu_ctx
    if not ctx then return end
    local parent = (gethui and gethui()) or CoreGui
    local old = parent:FindFirstChild("zeusx_search")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "zeusx_search"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 3500
    sg.Parent = parent

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 360, 0, 44)
    box.Position = UDim2.new(0.5, -180, 0, 60)
    box.BackgroundColor3 = Color3.fromRGB(28, 20, 44)
    box.BackgroundTransparency = 0.15
    box.BorderSizePixel = 0
    box.PlaceholderText = "поиск настройки..."
    box.Text = ""
    box.TextColor3 = Color3.fromRGB(235, 225, 250)
    box.PlaceholderColor3 = Color3.fromRGB(140, 120, 180)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 14
    box.ClearTextOnFocus = false
    box.Parent = sg
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(180, 130, 255)
    s.Thickness = 1.4
    s.Parent = box
    box:CaptureFocus()

    box.FocusLost:Connect(function()
        local q = string.lower(box.Text)
        sg:Destroy()
        if q == "" then return end
        for _, item in ipairs(getgenv().zeusx_searchIndex or {}) do
            if string.find(string.lower(item.name), q, 1, true) then
                if ctx.setActiveTab then ctx.setActiveTab(item.tab) end
                if getgenv().zeusx_pushNotify then
                    getgenv().zeusx_pushNotify("→ " .. item.tab .. " · " .. item.name, Color3.fromRGB(60, 120, 60))
                end
                return
            end
        end
        if getgenv().zeusx_pushNotify then
            getgenv().zeusx_pushNotify("не найдено", Color3.fromRGB(140, 40, 60))
        end
    end)
end

getgenv().zeusx_openKeybinds = function()
    local cfg = getgenv().zeusx_cfg
    local parent = (gethui and gethui()) or CoreGui
    local old = parent:FindFirstChild("zeusx_keybinds")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "zeusx_keybinds"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 3500
    sg.Parent = parent

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 360, 0, 400)
    frame.Position = UDim2.new(0.5, -180, 0.5, -200)
    frame.BackgroundColor3 = Color3.fromRGB(18, 12, 28)
    frame.BackgroundTransparency = 0.1
    frame.BorderSizePixel = 0
    frame.Parent = sg
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(180, 130, 255)
    s.Thickness = 1.4
    s.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "⌨ KEYBINDS"
    title.TextColor3 = Color3.fromRGB(180, 130, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.Parent = frame

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -20, 1, -100)
    list.Position = UDim2.new(0, 10, 0, 60)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.CanvasSize = UDim2.new(0, 0, 0, 0)
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = list

    local function makeRow(name, get, set)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 36)
        row.BackgroundColor3 = Color3.fromRGB(38, 28, 58)
        row.BackgroundTransparency = 0.4
        row.BorderSizePixel = 0
        row.Parent = list
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -120, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = name
        lbl.TextColor3 = Color3.fromRGB(235, 225, 250)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 100, 0, 26)
        btn.Position = UDim2.new(1, -110, 0.5, -13)
        btn.BackgroundColor3 = Color3.fromRGB(52, 38, 80)
        btn.BackgroundTransparency = 0.3
        btn.Text = tostring(get())
        btn.TextColor3 = Color3.fromRGB(220, 150, 255)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.BorderSizePixel = 0
        btn.Parent = row
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            btn.Text = "нажми..."
            local conn
            conn = UIS.InputBegan:Connect(function(i, gpe)
                if gpe then return end
                if conn then conn:Disconnect() end
                local newKey = i.KeyCode ~= Enum.KeyCode.Unknown and i.KeyCode or i.UserInputType
                set(newKey)
                btn.Text = tostring(newKey)
            end)
        end)
    end

    makeRow("aim key", function() return cfg.Aim.Key end, function(v) cfg.Aim.Key = v end)
    makeRow("fast key", function() return cfg.Aim.FastKey end, function(v) cfg.Aim.FastKey = v end)
    makeRow("trigger key", function() return cfg.Trigger.Key end, function(v) cfg.Trigger.Key = v end)
    makeRow("noclip", function() return cfg.Noclip.Key end, function(v) cfg.Noclip.Key = v end)
    makeRow("fly", function() return cfg.Fly.Key end, function(v) cfg.Fly.Key = v end)
    makeRow("long jump", function() return cfg.Move.LongJumpKey end, function(v) cfg.Move.LongJumpKey = v end)
    makeRow("panic", function() return cfg.Misc.PanicKey end, function(v) cfg.Misc.PanicKey = v end)

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(1, -40, 0, 32)
    close.Position = UDim2.new(0, 20, 1, -46)
    close.BackgroundColor3 = Color3.fromRGB(140, 30, 30)
    close.BackgroundTransparency = 0.2
    close.Text = "закрыть"
    close.TextColor3 = Color3.fromRGB(255, 255, 255)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 13
    close.BorderSizePixel = 0
    close.Parent = frame
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)
    close.MouseButton1Click:Connect(function() sg:Destroy() end)
end

getgenv().zeusx_log("part", "13/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 14/16 — MAIN LOOP + PANIC
-- ============================================================

local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")

getgenv().zeusx_panic = function()
    if getgenv().zeusx_disableAll then
        getgenv().zeusx_disableAll()
    end
end

UIS.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    local cfg = getgenv().zeusx_cfg
    if cfg.Misc.PanicKey and i.KeyCode == cfg.Misc.PanicKey then
        getgenv().zeusx_panic()
    end
end)

RunService.RenderStepped:Connect(function()
    if getgenv().zeusx_updateAim then getgenv().zeusx_updateAim() end
    if getgenv().zeusx_updateFovCircle then getgenv().zeusx_updateFovCircle() end
    if getgenv().zeusx_updateSilent then getgenv().zeusx_updateSilent() end
    if getgenv().zeusx_updateTrigger then getgenv().zeusx_updateTrigger() end
    if getgenv().zeusx_updatePrefire then getgenv().zeusx_updatePrefire() end
    if getgenv().zeusx_renderESP then getgenv().zeusx_renderESP() end
    if getgenv().zeusx_renderSkeleton then getgenv().zeusx_renderSkeleton() end
    if getgenv().zeusx_renderChams then getgenv().zeusx_renderChams() end
    if getgenv().zeusx_renderArrows then getgenv().zeusx_renderArrows() end
    if getgenv().zeusx_renderRings then getgenv().zeusx_renderRings() end
    if getgenv().zeusx_updateWallhack then getgenv().zeusx_updateWallhack() end
    if getgenv().zeusx_updateNoclip then getgenv().zeusx_updateNoclip() end
    if getgenv().zeusx_updateFly then getgenv().zeusx_updateFly() end
    if getgenv().zeusx_updateMove then getgenv().zeusx_updateMove() end
    if getgenv().zeusx_renderFps then getgenv().zeusx_renderFps() end
    if getgenv().zeusx_renderStreak then getgenv().zeusx_renderStreak() end
    if getgenv().zeusx_renderCrosshair then getgenv().zeusx_renderCrosshair() end
end)

getgenv().zeusx_log("part", "14/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 15/16 — LAUNCH (NO KEYGATE)
-- ============================================================

if getgenv().zeusx_create_menu then
    getgenv().zeusx_create_menu()
else
    getgenv().zeusx_log("FATAL", "part 15/16: zeusx_create_menu missing")
end

getgenv().zeusx_log("part", "15/16 OK")
-- ============================================================
-- Zeus-X Lite v3.4 · ЧАСТЬ 16/16 — AUTOSAVE + FINAL
-- ============================================================

local RunService = game:GetService("RunService")

task.spawn(function()
    while task.wait(30) do
        local cfg = getgenv().zeusx_cfg
        if cfg and cfg.Misc and cfg.Misc.SaveOnChange then
            if getgenv().zeusx_saveConfig then
                pcall(getgenv().zeusx_saveConfig, cfg.Misc.AutoSaveSlot)
            end
        end
    end
end)

if getgenv().zeusx_loadConfig then
    pcall(getgenv().zeusx_loadConfig, "default")
end

getgenv().zeusx_log("part", "16/16 OK")
getgenv().zeusx_log("done", "Zeus-X Lite v3.4 loaded")
