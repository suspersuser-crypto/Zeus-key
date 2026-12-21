-- zeusx-mini.lua v2 | Luau | Delta / Codex
-- Только Aim + ESP. Максимальная защита, никаких hookfunction/hookmetamethod.

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Workspace    = game:GetService("Workspace")
local CoreGui      = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local LocalPlayer  = Players.LocalPlayer
local Camera       = Workspace.CurrentCamera

local CFG = {
    aim = {
        enabled = true,
        key = Enum.UserInputType.MouseButton2,
        fov = 90,
        smooth = 0.22,
        reactionMs = 140,
        jitterDeg = 0.25,
        maxTurnSpeedDeg = 420,
        teamCheck = true,
        visibleCheck = false,
        part = "Head",
        showFovCircle = true,
        humanize = true,
        autoDisableOnKick = true,
    },
    esp = {
        enabled = true,
        box = true,
        name = true,
        health = true,
        distance = true,
        tracer = false,
        maxDist = 650,
        teamCheck = true,
        colorEnemy = Color3.fromRGB(255, 70, 90),
        colorTeam = Color3.fromRGB(70, 170, 255),
        thickness = 1.5,
        refreshMs = 140,
        renderMs = 40,
        hideInScreenshot = false,
    },
    safety = {
        panicKey = Enum.KeyCode.End,
        disableInBlacklist = true,
        disableOnKick = true,
        disableOnDeath = true,
        disableOnLag = true,
        lagThresholdMs = 350,
        warnOnAdmin = true,
    },
    menu = {
        tab = "Aim",
    },
}

local DANGEROUS_GAMES = {
    [2788229376] = "Da Hood",
    [1603317375] = "Da Hood (alt)",
    [3454692743] = "Rivals",
    [286090429]  = "Arsenal",
    [131623655]  = "Phantom Forces",
    [352817005]  = "BedWars",
    [142151518]  = "Murder Mystery 2",
    [5099309965] = "Blade Ball",
}

local SUSPICIOUS_NAMES = {
    "anticheat", "anti_cheat", "ac_", "detector", "detection",
    "moderator", "moderatorpanel", "adminpanel", "serverguard",
}

local state = {
    isDangerousGame = DANGEROUS_GAMES[game.PlaceId] ~= nil,
    hasSuspiciousObjects = false,
    kickedWarning = false,
    lastPing = 0,
    aimHeld = false,
    aimReactionStart = 0,
    aimTarget = nil,
}

local function scanSuspicious()
    local roots = { Workspace, game:GetService("ReplicatedStorage") }
    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetChildren()) do
            local n = string.lower(obj.Name)
            for _, kw in ipairs(SUSPICIOUS_NAMES) do
                if string.find(n, kw, 1, true) then
                    state.hasSuspiciousObjects = true
                    return true
                end
            end
        end
    end
    return false
end

pcall(scanSuspicious)

local function w2s(pos)
    local sp, on = Camera:WorldToViewportPoint(pos)
    if not on or sp.Z <= 0 then return nil end
    return Vector2.new(sp.X, sp.Y)
end

local function isTeam(p)
    return p.Team ~= nil and p.Team == LocalPlayer.Team
end

local function getPart(char, name)
    if not char then return nil end
    local p = char:FindFirstChild(name)
    if p and p:IsA("BasePart") then return p end
    return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function rayVisible(char, part)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
    local hit = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, params)
    return hit == nil or (hit.Instance and hit.Instance:IsDescendantOf(char))
end

local function disableAll(reason)
    if reason then
        print("[zeusx-mini] disableAll:", reason)
    end
    CFG.aim.enabled = false
    CFG.esp.enabled = false
    if getgenv().zeusx_mini_refresh then
        pcall(getgenv().zeusx_mini_refresh)
    end
end

getgenv().zeusxmini = {
    CFG = CFG, state = state,
    w2s = w2s, isTeam = isTeam, getPart = getPart, rayVisible = rayVisible,
    disableAll = disableAll,
    DANGEROUS_GAMES = DANGEROUS_GAMES,
    SUSPICIOUS_NAMES = SUSPICIOUS_NAMES,
}

print("[zeusx-mini v2] 1/5 OK")
-- 2/5 — Кэш целей (обновляется 140мс) + safety-циклы.

local M = getgenv().zeusxmini
local CFG = M.CFG
local state = M.state
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Stats = game:GetService("Stats")
local LogService = game:GetService("LogService")

local cache = {}
local cacheAccum = 0

local function buildCache()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local head = p.Character:FindFirstChild("Head")
            if hum and hrp and hum.Health > 0 and head then
                table.insert(list, {
                    player = p, char = p.Character, hum = hum,
                    root = hrp, head = head, team = M.isTeam(p),
                })
            end
        end
    end
    cache = list
end

RunService.Heartbeat:Connect(function(dt)
    cacheAccum += dt
    if cacheAccum >= CFG.esp.refreshMs / 1000 then
        cacheAccum = 0
        buildCache()
    end
end)

M.cache = function() return cache end

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.UserInputType == CFG.aim.key then
        state.aimHeld = true
        state.aimReactionStart = tick()
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == CFG.aim.key then
        state.aimHeld = false
        state.aimReactionStart = 0
        state.aimTarget = nil
    end
end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == CFG.safety.panicKey then
        M.disableAll("panic key")
    end
end)

local function watchKick()
    if not CFG.safety.disableOnKick then return end
    pcall(function()
        LogService.MessageOut:Connect(function(msg)
            local l = string.lower(msg)
            if string.find(l, "kick") or string.find(l, "banned") or string.find(l, "detected") then
                state.kickedWarning = true
                M.disableAll("kick warning")
            end
        end)
    end)
end
watchKick()

RunService.Heartbeat:Connect(function()
    if not CFG.safety.disableOnLag then return end
    pcall(function()
        local ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        state.lastPing = ping
        if ping > CFG.safety.lagThresholdMs then
            M.disableAll("high ping")
        end
    end)
end)

LocalPlayer.CharacterAdded:Connect(function()
    if CFG.safety.disableOnDeath then
        task.wait(0.6)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Died:Connect(function()
                M.disableAll("player died")
            end)
        end
    end
end)

print("[zeusx-mini v2] 2/5 OK")
-- 3/5 — ESP через Drawing, рендер ~25 FPS, кэш целей общий.

local M = getgenv().zeusxmini
local CFG = M.CFG
local RunService = game:GetService("RunService")
local Camera = game:GetService("Workspace").CurrentCamera
local Players = game:GetService("Players")

local espStore = {}

local function createEsp(entry)
    local d = {}
    d.box = Drawing.new("Square")
    d.box.Thickness = CFG.esp.thickness
    d.box.Filled = false
    d.box.Visible = false

    d.name = Drawing.new("Text")
    d.name.Size = 13
    d.name.Center = true
    d.name.Outline = true
    d.name.Visible = false

    d.hp = Drawing.new("Square")
    d.hp.Thickness = 2
    d.hp.Filled = true
    d.hp.Visible = false

    d.dist = Drawing.new("Text")
    d.dist.Size = 11
    d.dist.Center = true
    d.dist.Outline = true
    d.dist.Visible = false

    d.tracer = Drawing.new("Line")
    d.tracer.Thickness = 1
    d.tracer.Visible = false

    espStore[entry.player] = d
    return d
end

local function removeEsp(player)
    local d = espStore[player]
    if not d then return end
    d.box:Remove(); d.name:Remove(); d.hp:Remove(); d.dist:Remove(); d.tracer:Remove()
    espStore[player] = nil
end

local function hideEsp(d)
    d.box.Visible = false
    d.name.Visible = false
    d.hp.Visible = false
    d.dist.Visible = false
    d.tracer.Visible = false
end

local renderAccum = 0
RunService.RenderStepped:Connect(function(dt)
    if not Drawing then return end
    renderAccum += dt
    if renderAccum < CFG.esp.renderMs / 1000 then return end
    renderAccum = 0

    local cache = M.cache()
    local seen = {}
    local myPos = Camera.CFrame.Position

    for _, e in ipairs(cache) do
        seen[e.player] = true
        local d = espStore[e.player]
        if not d then d = createEsp(e) end

        local show = CFG.esp.enabled
        if show and CFG.esp.teamCheck and e.team then show = false end
        local dist = 0
        if show then
            dist = (myPos - e.root.Position).Magnitude
            if dist > CFG.esp.maxDist then show = false end
        end
        if not show then hideEsp(d); continue end

        local top = M.w2s(e.head.Position + Vector3.new(0, 0.8, 0))
        local bot = M.w2s(e.root.Position - Vector3.new(0, 3, 0))
        if not top or not bot then hideEsp(d); continue end

        local h = bot.Y - top.Y
        local w = h * 0.5
        local x = top.X - w / 2
        local y = top.Y
        local color = e.team and CFG.esp.colorTeam or CFG.esp.colorEnemy
        local trans = 0.15

        d.box.Color = color
        d.box.Transparency = trans
        d.box.Size = Vector2.new(w, h)
        d.box.Position = Vector2.new(x, y)
        d.box.Visible = CFG.esp.box

        if CFG.esp.name then
            d.name.Text = e.player.DisplayName
            d.name.Color = Color3.fromRGB(255, 255, 255)
            d.name.Transparency = 1
            d.name.Position = Vector2.new(top.X, top.Y - 16)
            d.name.Visible = true
        else
            d.name.Visible = false
        end

        if CFG.esp.health then
            local ratio = math.clamp(e.hum.Health / e.hum.MaxHealth, 0, 1)
            local bh = h * ratio
            d.hp.Color = Color3.fromRGB(80, 255, 140)
            d.hp.Transparency = trans
            d.hp.Size = Vector2.new(3, bh)
            d.hp.Position = Vector2.new(x - 6, y + (h - bh))
            d.hp.Visible = true
        else
            d.hp.Visible = false
        end

        if CFG.esp.distance then
            d.dist.Text = string.format("%d", math.floor(dist))
            d.dist.Color = Color3.fromRGB(220, 220, 220)
            d.dist.Transparency = 1
            d.dist.Position = Vector2.new(top.X, bot.Y + 2)
            d.dist.Visible = true
        else
            d.dist.Visible = false
        end

        if CFG.esp.tracer then
            d.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            d.tracer.To = Vector2.new(top.X, top.Y + h / 2)
            d.tracer.Color = color
            d.tracer.Transparency = trans
            d.tracer.Visible = true
        else
            d.tracer.Visible = false
        end
    end

    for player, d in pairs(espStore) do
        if not seen[player] then hideEsp(d) end
    end
end)

Players.PlayerRemoving:Connect(removeEsp)

print("[zeusx-mini v2] 3/5 OK")
-- 4/5 — Aim: human-like, реакция, jitter, ограничение скорости поворота.

local M = getgenv().zeusxmini
local CFG = M.CFG
local state = M.state
local RunService = game:GetService("RunService")
local Camera = game:GetService("Workspace").CurrentCamera
local UIS = game:GetService("UserInputService")

local function pickTarget()
    local cache = M.cache()
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestD = nil, CFG.aim.fov

    for _, e in ipairs(cache) do
        if CFG.aim.teamCheck and e.team then continue end
        local part = M.getPart(e.char, CFG.aim.part)
        if not part then continue end
        local sc = M.w2s(part.Position)
        if not sc then continue end
        local d = (sc - center).Magnitude
        if d < bestD then
            if CFG.aim.visibleCheck and not M.rayVisible(e.char, part) then continue end
            bestD = d
            best = { part = part, entry = e }
        end
    end
    return best
end

local function applyAim(dt, target)
    local camCF = Camera.CFrame
    local curDir = camCF.LookVector
    local desDir = (target.part.Position - camCF.Position).Unit

    local dot = math.clamp(curDir:Dot(desDir), -1, 1)
    local angle = math.acos(dot)

    local maxRad = math.rad(CFG.aim.maxTurnSpeedDeg) * dt
    local stepAngle = math.min(angle, maxRad)

    local alpha = 1 - CFG.aim.smooth
    local moveAngle = math.min(angle * alpha, stepAngle)

    if moveAngle < 0.0001 then return end

    local axis = curDir:Cross(desDir)
    if axis.Magnitude < 0.0001 then
        axis = Vector3.new(0, 1, 0)
    else
        axis = axis.Unit
    end

    local newDir = CFrame.fromAxisAngle(axis, moveAngle) * curDir

    if CFG.aim.humanize and CFG.aim.jitterDeg > 0 then
        local j = math.rad(CFG.aim.jitterDeg)
        local rx = (math.random() - 0.5) * j
        local ry = (math.random() - 0.5) * j
        newDir = (CFrame.Angles(rx, ry, 0) * newDir)
    end

    Camera.CFrame = CFrame.new(camCF.Position, camCF.Position + newDir.Unit)
end

RunService.RenderStepped:Connect(function(dt)
    if not CFG.aim.enabled or not state.aimHeld then return end
    if state.isDangerousGame and CFG.safety.disableInBlacklist then return end

    if state.aimReactionStart > 0 then
        local elapsed = (tick() - state.aimReactionStart) * 1000
        if elapsed < CFG.aim.reactionMs then return end
    end

    local target = state.aimTarget
    if not target or not target.part or not target.part.Parent then
        target = pickTarget()
        state.aimTarget = target
    end
    if not target then return end

    applyAim(dt, target)
end)

-- сброс залипания цели при движении мыши вручную
UIS.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement and not state.aimHeld then
        state.aimTarget = nil
    end
end)

M.pickTarget = pickTarget

print("[zeusx-mini v2] 4/5 OK")
-- 5/5 — Меню стеклянное, сворачивание в капсулу Z, вкладки Aim/ESP/Safety.

local M = getgenv().zeusxmini
local CFG = M.CFG
local state = M.state
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local Camera = game:GetService("Workspace").CurrentCamera

local C = {
    bg = Color3.fromRGB(16, 12, 26),
    panel = Color3.fromRGB(38, 28, 58),
    accent = Color3.fromRGB(180, 130, 255),
    accentD = Color3.fromRGB(110, 70, 190),
    text = Color3.fromRGB(240, 235, 255),
    dim = Color3.fromRGB(170, 155, 200),
    red = Color3.fromRGB(255, 92, 122),
    green = Color3.fromRGB(125, 255, 176),
}

local old = CoreGui:FindFirstChild("zeusx_mini_menu")
if old then old:Destroy() end

local vp = Camera.ViewportSize
local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
local W = isMobile and math.floor(vp.X * 0.94) or 560
local H = isMobile and math.floor(vp.Y * 0.72) or 430
if W < 320 then W = 320 end
if H < 360 then H = 360 end

local sg = Instance.new("ScreenGui")
sg.Name = "zeusx_mini_menu"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = CoreGui

local win = Instance.new("Frame")
win.Size = UDim2.new(0, W, 0, H)
win.Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2)
win.BackgroundColor3 = C.bg
win.BackgroundTransparency = 0.15
win.BorderSizePixel = 0
win.Active = true
win.Draggable = true
win.Visible = true
win.Parent = sg
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 16)
local ws = Instance.new("UIStroke")
ws.Color = C.accent
ws.Thickness = 1.4
ws.Transparency = 0.3
ws.Parent = win

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 44)
bar.BackgroundTransparency = 1
bar.Parent = win

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -220, 1, 0)
title.Position = UDim2.new(0, 16, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Zeus-X Mini v2"
title.TextColor3 = C.accent
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = bar

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0, 190, 1, 0)
statusLbl.Position = UDim2.new(1, -250, 0, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = ""
statusLbl.TextColor3 = C.dim
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Right
statusLbl.Parent = bar

local function iconBtn(xo, txt, bg, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 30, 0, 30)
    b.Position = UDim2.new(1, xo, 0, 7)
    b.BackgroundColor3 = bg
    b.Text = txt
    b.TextColor3 = C.dim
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
    if not M.dock then
        local dock = Instance.new("TextButton")
        dock.Size = UDim2.new(0, 46, 0, 46)
        dock.Position = UDim2.new(0, 16, 0.5, -23)
        dock.BackgroundColor3 = C.accentD
        dock.BackgroundTransparency = 0.1
        dock.Text = "Z"
        dock.TextColor3 = Color3.fromRGB(255, 255, 255)
        dock.Font = Enum.Font.GothamBlack
        dock.TextSize = 20
        dock.BorderSizePixel = 0
        dock.Parent = sg
        Instance.new("UICorner", dock).CornerRadius = UDim.new(1, 0)
        dock.MouseButton1Click:Connect(function()
            win.Visible = true
            dock:Destroy()
            M.dock = nil
        end)
        M.dock = dock
    end
end

iconBtn(-68, "—", Color3.fromRGB(40, 30, 60), toggleDock)
iconBtn(-32, "×", Color3.fromRGB(60, 25, 32), function()
    sg:Destroy()
    if M.dock then M.dock:Destroy(); M.dock = nil end
end)

local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, -20, 0, 30)
tabsBar.Position = UDim2.new(0, 10, 0, 48)
tabsBar.BackgroundTransparency = 1
tabsBar.Parent = win
local tl = Instance.new("UIListLayout")
tl.FillDirection = Enum.FillDirection.Horizontal
tl.Padding = UDim.new(0, 6)
tl.Parent = tabsBar

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -90)
content.Position = UDim2.new(0, 10, 0, 84)
content.BackgroundTransparency = 1
content.Parent = win

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, 0, 1, 0)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = C.accent
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = content
local ll = Instance.new("UIListLayout")
ll.Padding = UDim.new(0, 6)
ll.Parent = scroll

local function clear()
    for _, c in ipairs(scroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
end

local function section(text)
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, -8, 0, 22)
    h.BackgroundTransparency = 1
    h.Text = "  " .. text
    h.TextColor3 = C.accent
    h.Font = Enum.Font.GothamBold
    h.TextSize = 12
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Parent = scroll
end

local function note(text, color)
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, -8, 0, 30)
    h.BackgroundColor3 = Color3.fromRGB(26, 18, 40)
    h.BackgroundTransparency = 0.25
    h.Text = "  " .. text
    h.TextColor3 = color or C.dim
    h.Font = Enum.Font.Gotham
    h.TextSize = 12
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Parent = scroll
    Instance.new("UICorner", h).CornerRadius = UDim.new(0, 8)
end

local function toggle(label, get, set)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 36)
    row.BackgroundColor3 = C.panel
    row.BackgroundTransparency = 0.55
    row.BorderSizePixel = 0
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 44, 0, 24)
    sw.Position = UDim2.new(1, -56, 0.5, -12)
    sw.BackgroundColor3 = get() and C.accentD or Color3.fromRGB(45, 35, 65)
    sw.BorderSizePixel = 0
    sw.Parent = row
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = get() and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row
    btn.MouseButton1Click:Connect(function()
        local nv = not get()
        set(nv)
        TweenService:Create(sw, TweenInfo.new(0.18), { BackgroundColor3 = nv and C.accentD or Color3.fromRGB(45, 35, 65) }):Play()
        TweenService:Create(knob, TweenInfo.new(0.18), {
            Position = nv and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        }):Play()
    end)
end

local function slider(label, minV, maxV, get, set, fmt)
    fmt = fmt or "%d"
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 50)
    row.BackgroundColor3 = C.panel
    row.BackgroundTransparency = 0.55
    row.BorderSizePixel = 0
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -110, 0, 18)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0, 60, 0, 18)
    val.Position = UDim2.new(1, -72, 0, 6)
    val.BackgroundTransparency = 1
    val.Text = string.format(fmt, get())
    val.TextColor3 = C.dim
    val.Font = Enum.Font.Gotham
    val.TextSize = 12
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -24, 0, 6)
    track.Position = UDim2.new(0, 12, 1, -16)
    track.BackgroundColor3 = Color3.fromRGB(30, 22, 48)
    track.BorderSizePixel = 0
    track.Parent = row
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = C.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function refresh()
        local v = math.clamp(get(), minV, maxV)
        local pct = (v - minV) / (maxV - minV)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
        val.Text = string.format(fmt, v)
    end
    refresh()

    local drag = false
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true
            local function upd()
                local m = UIS:GetMouseLocation()
                local rel = math.clamp((m.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                set(minV + (maxV - minV) * rel)
                refresh()
            end
            upd()
            local c1 = UIS.InputChanged:Connect(function(ii)
                if drag and (ii.UserInputType == Enum.UserInputType.MouseMovement or ii.UserInputType == Enum.UserInputType.Touch) then
                    upd()
                end
            end)
            local c2 = UIS.InputEnded:Connect(function(ii)
                if ii.UserInputType == Enum.UserInputType.MouseButton1 or ii.UserInputType == Enum.UserInputType.Touch then
                    drag = false
                    c1:Disconnect(); c2:Disconnect()
                end
            end)
        end
    end)
end

local function dropdown(label, options, get, set)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 40)
    row.BackgroundColor3 = C.panel
    row.BackgroundTransparency = 0.55
    row.BorderSizePixel = 0
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 150, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = C.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 130, 0, 26)
    btn.Position = UDim2.new(1, -142, 0.5, -13)
    btn.BackgroundColor3 = Color3.fromRGB(52, 38, 80)
    btn.BackgroundTransparency = 0.2
    btn.Text = tostring(get())
    btn.TextColor3 = C.accent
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
end

local tabs = {}
local function build(name)
    clear()
    if name == "Aim" then
        section("AIM")
        toggle("Enabled", function() return CFG.aim.enabled end, function(v) CFG.aim.enabled = v end)
        slider("FOV", 20, 400, function() return CFG.aim.fov end, function(v) CFG.aim.fov = math.floor(v) end, "%d")
        slider("Smooth", 0.05, 1, function() return CFG.aim.smooth end, function(v) CFG.aim.smooth = v end, "%.2f")
        slider("Reaction ms", 0, 400, function() return CFG.aim.reactionMs end, function(v) CFG.aim.reactionMs = math.floor(v) end, "%d")
        slider("Max Turn deg/s", 60, 900, function() return CFG.aim.maxTurnSpeedDeg end, function(v) CFG.aim.maxTurnSpeedDeg = math.floor(v) end, "%d")
        slider("Jitter deg", 0, 1, function() return CFG.aim.jitterDeg end, function(v) CFG.aim.jitterDeg = v end, "%.2f")
        toggle("Humanize", function() return CFG.aim.humanize end, function(v) CFG.aim.humanize = v end)
        toggle("Team Check", function() return CFG.aim.teamCheck end, function(v) CFG.aim.teamCheck = v end)
        toggle("Visible Check", function() return CFG.aim.visibleCheck end, function(v) CFG.aim.visibleCheck = v end)
        dropdown("Part", { "Head", "HumanoidRootPart", "UpperTorso" }, function() return CFG.aim.part end, function(v) CFG.aim.part = v end)
    elseif name == "ESP" then
        section("ESP")
        toggle("Enabled", function() return CFG.esp.enabled end, function(v) CFG.esp.enabled = v end)
        toggle("Box", function() return CFG.esp.box end, function(v) CFG.esp.box = v end)
        toggle("Name", function() return CFG.esp.name end, function(v) CFG.esp.name = v end)
        toggle("Health", function() return CFG.esp.health end, function(v) CFG.esp.health = v end)
        toggle("Distance", function() return CFG.esp.distance end, function(v) CFG.esp.distance = v end)
        toggle("Tracer", function() return CFG.esp.tracer end, function(v) CFG.esp.tracer = v end)
        toggle("Team Check", function() return CFG.esp.teamCheck end, function(v) CFG.esp.teamCheck = v end)
        slider("Max Dist", 100, 2500, function() return CFG.esp.maxDist end, function(v) CFG.esp.maxDist = math.floor(v) end, "%d")
        slider("Thickness", 1, 4, function() return CFG.esp.thickness end, function(v) CFG.esp.thickness = v end, "%.1f")
    elseif name == "Safety" then
        section("SAFETY")
        if state.isDangerousGame then
            note("⚠ Обнаружена игра с античитом: " .. M.DANGEROUS_GAMES[game.PlaceId], C.red)
        elseif state.hasSuspiciousObjects then
            note("⚠ Найдены античит-объекты в игре", C.red)
        else
            note("✓ Подозрительных объектов не найдено", C.green)
        end
        toggle("Disable in dangerous games", function() return CFG.safety.disableInBlacklist end, function(v) CFG.safety.disableInBlacklist = v end)
        toggle("Disable on kick warning", function() return CFG.safety.disableOnKick end, function(v) CFG.safety.disableOnKick = v end)
        toggle("Disable on death", function() return CFG.safety.disableOnDeath end, function(v) CFG.safety.disableOnDeath = v end)
        toggle("Disable on high ping", function() return CFG.safety.disableOnLag end, function(v) CFG.safety.disableOnLag = v end)
        slider("Lag threshold ms", 150, 800, function() return CFG.safety.lagThresholdMs end, function(v) CFG.safety.lagThresholdMs = math.floor(v) end, "%d")
        section("QUICK")
        local panic = Instance.new("TextButton")
        panic.Size = UDim2.new(1, -8, 0, 38)
        panic.BackgroundColor3 = C.red
        panic.BackgroundTransparency = 0.2
        panic.Text = "PANIC (выключить всё)"
        panic.TextColor3 = Color3.fromRGB(255, 255, 255)
        panic.Font = Enum.Font.GothamBold
        panic.TextSize = 13
        panic.BorderSizePixel = 0
        panic.Parent = scroll
        Instance.new("UICorner", panic).CornerRadius = UDim.new(0, 10)
        panic.MouseButton1Click:Connect(function()
            M.disableAll("manual panic")
        end)
    end
end

local function setTab(name)
    for n, b in pairs(tabs) do
        b.BackgroundColor3 = C.panel
        b.BackgroundTransparency = 0.3
        b.TextColor3 = C.dim
    end
    local tab = tabs[name]
    if tab then
        tab.BackgroundColor3 = C.accentD
        tab.BackgroundTransparency = 0.1
        tab.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    CFG.menu.tab = name
    build(name)
end

for i, name in ipairs({ "Aim", "ESP", "Safety" }) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 90, 0, 26)
    b.BackgroundColor3 = C.panel
    b.BackgroundTransparency = 0.3
    b.Text = name
    b.TextColor3 = C.dim
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.LayoutOrder = i
    b.Parent = tabsBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function() setTab(name) end)
    tabs[name] = b
end

setTab(CFG.menu.tab or "Aim")

if Drawing then
    local fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 1.5
    fovCircle.NumSides = 64
    fovCircle.Filled = false
    fovCircle.Transparency = 0.7
    fovCircle.Color = Color3.fromRGB(180, 130, 255)
    fovCircle.Visible = false
    RunService.RenderStepped:Connect(function()
        local show = CFG.aim.enabled and CFG.aim.showFovCircle
        if state.isDangerousGame and CFG.safety.disableInBlacklist then show = false end
        fovCircle.Visible = show
        if show then
            fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            fovCircle.Radius = CFG.aim.fov
        end
    end)
end

RunService.Heartbeat:Connect(function()
    if state.isDangerousGame and CFG.safety.disableInBlacklist then
        statusLbl.Text = "⚠ DANGEROUS GAME — SAFE MODE"
        statusLbl.TextColor3 = C.red
    elseif state.kickedWarning then
        statusLbl.Text = "⚠ KICK WARNING — DISABLED"
        statusLbl.TextColor3 = C.red
    else
        statusLbl.Text = "✓ " .. (state.lastPing > 0 and ("ping " .. math.floor(state.lastPing) .. "ms") or "ready")
        statusLbl.TextColor3 = C.green
    end
end)

getgenv().zeusx_mini_refresh = function()
    build(CFG.menu.tab or "Aim")
end

print("[zeusx-mini v2] 5/5 OK — loaded")