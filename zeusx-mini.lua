-- zeusx-mini.lua | Luau | Delta / Codex
-- Лёгкая версия: Aim + Silent Aim + ESP. Оптимизировано под телефон.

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
        fov = 120,
        smooth = 0.25,
        teamCheck = true,
        visibleCheck = false,
        part = "Head",
        showFovCircle = true,
    },
    silent = {
        enabled = false,
        hitChance = 90,
        teamCheck = true,
        visibleCheck = false,
        part = "Head",
    },
    esp = {
        enabled = true,
        box = true,
        name = true,
        health = true,
        distance = true,
        maxDist = 800,
        teamCheck = true,
        colorEnemy = Color3.fromRGB(255, 70, 90),
        colorTeam = Color3.fromRGB(70, 170, 255),
        thickness = 1.5,
        refreshMs = 120,
        renderMs = 33,
    },
    menu = {
        visible = true,
        tab = "Aim",
    },
}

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
    local origin = Camera.CFrame.Position
    local target = part.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
    local hit = Workspace:Raycast(origin, target - origin, params)
    return hit == nil or (hit.Instance and hit.Instance:IsDescendantOf(char))
end

getgenv().zeusxmini = {
    CFG = CFG,
    w2s = w2s,
    isTeam = isTeam,
    getPart = getPart,
    rayVisible = rayVisible,
}

print("[zeusx-mini] 1/6 OK")
-- 2/6 — Кэш целей обновляется раз в ~0.12с, не каждый кадр.

local M = getgenv().zeusxmini
local CFG = M.CFG
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local cache = {}

local function buildCache()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local head = p.Character:FindFirstChild("Head")
            if hum and hrp and hum.Health > 0 and head then
                table.insert(list, {
                    player = p,
                    char = p.Character,
                    hum = hum,
                    root = hrp,
                    head = head,
                    team = M.isTeam(p),
                })
            end
        end
    end
    cache = list
end

local accum = 0
RunService.Heartbeat:Connect(function(dt)
    accum += dt
    if accum >= CFG.esp.refreshMs / 1000 then
        accum = 0
        buildCache()
    end
end)

M.cache = function() return cache end

-- Предрасчёт: кто валиден для aim/silent
local aimHeld = false
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.UserInputType == CFG.aim.key then aimHeld = true end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == CFG.aim.key then aimHeld = false end
end)
M.aimHeld = function() return aimHeld end

print("[zeusx-mini] 2/6 OK")
-- 3/6 — ESP на Drawing, рендер раз в ~33мс (30 FPS для ESP).

local M = getgenv().zeusxmini
local CFG = M.CFG
local RunService = game:GetService("RunService")
local Camera = game:GetService("Workspace").CurrentCamera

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

    espStore[entry.player] = d
    return d
end

local function removeEsp(player)
    local d = espStore[player]
    if not d then return end
    d.box:Remove(); d.name:Remove(); d.hp:Remove(); d.dist:Remove()
    espStore[player] = nil
end

local function hideEsp(d)
    d.box.Visible = false
    d.name.Visible = false
    d.hp.Visible = false
    d.dist.Visible = false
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
        if show then
            local dist = (myPos - e.root.Position).Magnitude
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
        local dist = (myPos - e.root.Position).Magnitude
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
    end

    for player, d in pairs(espStore) do
        if not seen[player] then
            hideEsp(d)
        end
    end
end)

Players.PlayerRemoving:Connect(removeEsp)

print("[zeusx-mini] 3/6 OK")
-- 4/6 — Aim (camera lerp) + Silent (Raycast hook).

local M = getgenv().zeusxmini
local CFG = M.CFG
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local function pickTarget(fov, teamCheck, visibleCheck, partName)
    local cache = M.cache()
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestD = nil, fov
    for _, e in ipairs(cache) do
        if teamCheck and e.team then continue end
        local part = M.getPart(e.char, partName)
        if not part then continue end
        local sc = M.w2s(part.Position)
        if not sc then continue end
        local d = (sc - center).Magnitude
        if d < bestD then
            if visibleCheck and not M.rayVisible(e.char, part) then continue end
            bestD = d
            best = { part = part, entry = e }
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    if not CFG.aim.enabled or not M.aimHeld() then return end
    local target = pickTarget(CFG.aim.fov, CFG.aim.teamCheck, CFG.aim.visibleCheck, CFG.aim.part)
    if not target then return end
    local camCF = Camera.CFrame
    local newCF = CFrame.new(camCF.Position, target.part.Position)
    Camera.CFrame = camCF:Lerp(newCF, 1 - CFG.aim.smooth)
end)

local function silentTarget()
    if not CFG.silent.enabled then return nil end
    local roll = math.random(1, 100)
    if roll > CFG.silent.hitChance then return nil end
    return pickTarget(CFG.aim.fov, CFG.silent.teamCheck, CFG.silent.visibleCheck, CFG.silent.part)
end

if hookfunction then
    local origRaycast = Workspace.Raycast
    pcall(function()
        hookfunction(Workspace.Raycast, function(self, origin, direction, params)
            if self == Workspace then
                local t = silentTarget()
                if t then
                    return RaycastResult.new()
                end
            end
            return origRaycast(self, origin, direction, params)
        end)
    end)
end

local function silentFindPartOnRay(origin, direction, ignore)
    local t = silentTarget()
    if t then
        return t.part, t.part.Position, -direction.Unit
    end
    return nil
end

if hookfunction then
    local origFind = Workspace.FindPartOnRay
    pcall(function()
        hookfunction(Workspace.FindPartOnRay, function(self, origin, direction, ignore)
            if self == Workspace then
                local a, b, c = silentFindPartOnRay(origin, direction, ignore)
                if a then return a, b, c end
            end
            return origFind(self, origin, direction, ignore)
        end)
    end)
end

M.pickTarget = pickTarget

print("[zeusx-mini] 4/6 OK")
-- 5/6 — Меню: окно, вкладки, сворачивание в капсулу Z.

local M = getgenv().zeusxmini
local CFG = M.CFG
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
}

local old = CoreGui:FindFirstChild("zeusx_mini_menu")
if old then old:Destroy() end

local vp = Camera.ViewportSize
local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
local W = isMobile and math.floor(vp.X * 0.92) or 560
local H = isMobile and math.floor(vp.Y * 0.72) or 420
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
title.Size = UDim2.new(1, -180, 1, 0)
title.Position = UDim2.new(0, 16, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Zeus-X Mini"
title.TextColor3 = C.accent
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = bar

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

M._ui = {
    C = C, sg = sg, win = win, scroll = scroll, tabsBar = tabsBar, content = content,
    iconBtn = iconBtn, title = title,
}
M._tabs = {}

print("[zeusx-mini] 5/6 OK")
-- 6/6 — Вкладки (Aim / Silent / ESP), виджеты, построение, запуск.

local M = getgenv().zeusxmini
local CFG = M.CFG
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ui = M._ui
local C = ui.C
local scroll = ui.scroll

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

local function build(name)
    clear()
    if name == "Aim" then
        section("AIM")
        toggle("Enabled", function() return CFG.aim.enabled end, function(v) CFG.aim.enabled = v end)
        slider("FOV", 20, 400, function() return CFG.aim.fov end, function(v) CFG.aim.fov = math.floor(v) end, "%d")
        slider("Smooth", 0.05, 1, function() return CFG.aim.smooth end, function(v) CFG.aim.smooth = v end, "%.2f")
        toggle("Team Check", function() return CFG.aim.teamCheck end, function(v) CFG.aim.teamCheck = v end)
        toggle("Visible Check", function() return CFG.aim.visibleCheck end, function(v) CFG.aim.visibleCheck = v end)
        dropdown("Part", { "Head", "HumanoidRootPart", "UpperTorso" }, function() return CFG.aim.part end, function(v) CFG.aim.part = v end)
    elseif name == "Silent" then
        section("SILENT AIM")
        toggle("Enabled", function() return CFG.silent.enabled end, function(v) CFG.silent.enabled = v end)
        slider("Hit Chance", 0, 100, function() return CFG.silent.hitChance end, function(v) CFG.silent.hitChance = math.floor(v) end, "%d%%")
        toggle("Team Check", function() return CFG.silent.teamCheck end, function(v) CFG.silent.teamCheck = v end)
        toggle("Visible Check", function() return CFG.silent.visibleCheck end, function(v) CFG.silent.visibleCheck = v end)
        dropdown("Part", { "Head", "HumanoidRootPart", "UpperTorso" }, function() return CFG.silent.part end, function(v) CFG.silent.part = v end)
    elseif name == "ESP" then
        section("ESP")
        toggle("Enabled", function() return CFG.esp.enabled end, function(v) CFG.esp.enabled = v end)
        toggle("Box", function() return CFG.esp.box end, function(v) CFG.esp.box = v end)
        toggle("Name", function() return CFG.esp.name end, function(v) CFG.esp.name = v end)
        toggle("Health", function() return CFG.esp.health end, function(v) CFG.esp.health = v end)
        toggle("Distance", function() return CFG.esp.distance end, function(v) CFG.esp.distance = v end)
        toggle("Team Check", function() return CFG.esp.teamCheck end, function(v) CFG.esp.teamCheck = v end)
        slider("Max Dist", 100, 2000, function() return CFG.esp.maxDist end, function(v) CFG.esp.maxDist = math.floor(v) end, "%d")
        slider("Thickness", 1, 4, function() return CFG.esp.thickness end, function(v) CFG.esp.thickness = v end, "%.1f")
    end
end

local function setTab(name)
    for n, b in pairs(M._tabs) do
        b.BackgroundColor3 = C.panel
        b.BackgroundTransparency = 0.3
        b.TextColor3 = C.dim
    end
    local tab = M._tabs[name]
    if tab then
        tab.BackgroundColor3 = C.accentD
        tab.BackgroundTransparency = 0.1
        tab.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    CFG.menu.tab = name
    build(name)
end

for i, name in ipairs({ "Aim", "Silent", "ESP" }) do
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
    b.Parent = ui.tabsBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function() setTab(name) end)
    M._tabs[name] = b
end

setTab("Aim")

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
        fovCircle.Visible = show
        if show then
            fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            fovCircle.Radius = CFG.aim.fov
        end
    end)
end

print("[zeusx-mini] 6/6 OK — loaded")