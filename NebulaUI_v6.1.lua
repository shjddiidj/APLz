--[[
    NEBULA UI v6.0  ·  单文件：UI 库 + 内置示例

    直接全选执行：
        1. 立刻出现主界面，右下角始终有一个圆形悬浮球
        2. 点悬浮球 -> 关闭主界面；再点悬浮球 -> 打开主界面
        3. 图标在后台预加载，不会挡住界面
    关闭主界面只能用悬浮球，主界面右上角只有叉（销毁）。

    只当库用（不弹示例）：先执行 getgenv().NebulaNoDemo = true
    用法：
        local UI = Nebula.new({ Title = "MY HUB" })
        local tab = UI:Tab("Main", "home")
        local sec = tab:Section("Test", "bolt")
        sec:Toggle("Enable", true, function(v) end)
        sec:Slider("FOV", 1, 360, 120, function(v) end)
        UI:Ready()          -- 预加载图标并显示
        UI:Notify("Done", "Loaded")

    图标：WindUI / Lucide 素材 ID；也可传 "rbxassetid://123" 或纯数字。
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Tw = game:GetService("TweenService")
local RS = game:GetService("RunService")
local CP = game:GetService("ContentProvider")
local TS = game:GetService("TextService")

local Nebula = {}
Nebula.__index = Nebula
Nebula.Version = "6.0"

local C = {
    win = Color3.fromRGB(12, 14, 23),
    win2 = Color3.fromRGB(17, 20, 32),
    card = Color3.fromRGB(23, 26, 40),
    card2 = Color3.fromRGB(31, 35, 54),
    field = Color3.fromRGB(14, 16, 26),
    line = Color3.fromRGB(48, 54, 80),
    text = Color3.fromRGB(241, 244, 255),
    sub = Color3.fromRGB(134, 145, 178),
    a1 = Color3.fromRGB(140, 92, 255),
    a2 = Color3.fromRGB(0, 226, 255),
    a3 = Color3.fromRGB(255, 86, 198),
    ok = Color3.fromRGB(64, 236, 170),
    bad = Color3.fromRGB(240, 74, 110),
}
local WHITE = Color3.new(1, 1, 1)

local SEQ = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.a1),
    ColorSequenceKeypoint.new(0.33, C.a2),
    ColorSequenceKeypoint.new(0.66, C.a3),
    ColorSequenceKeypoint.new(1, C.a1),
})

local ACCENTS = { C.a1, C.a2, C.a3, C.ok }

-- 图标：取自 WindUI（Lucide 图标集，Footagesus/Icons）的公共素材 ID
local ICONS = {
    home = 98755624629571,
    aim = 134242818164054,
    tune = 85538382643347,
    user = 81589895647169,
    shield = 110987169760162,
    bolt = 130551565616516,
    cloud = 121226497050352,
    upload = 138212042425501,
    download = 134814648082393,
    close = 110786993356448,
    minimize = 118026365011536,
    power = 96479131758775,
    verified = 85262178816537,
    eye = 100033680381365,
    speed = 110273524101447,
    star = 136141469398409,
    layers = 81973586053257,
    groups = 115398113982385,
    code = 107380207681249,
    spark = 138635884129147,
    palette = 86350350950064,
    chart = 94078751170351,
    globe = 114238209622913,
    gear = 80758916183665,
    wave = 96340135183647,
    focus = 87563802520297,
    minus = 118026365011536,
    security = 110987169760162,
    grid = 81344910161871,
    down = 134243273101015,
    arrow = 129280608535523,
    check = 93898873302694,
    keyboard = 121474456068237,
    mouse = 117093892862228,
    radio = 82947033619201,
    add = 111774323017047,
    save = 126116963775616,
    copy = 78979572434545,
    refresh = 138133190015277,
    gamepad = 92483947987410,
    science = 128406680901165,
    texture = 81973586053257,
    gradient = 111679612185257,
    drag = 109058783556768,
    folder = 80846616596607,
    search = 121018724060431,
    bell = 97392696311902,
    info = 124560466474914,
    lock = 134724289526879,
    list = 113179976918783,
    trash = 109843431391323,
    sun = 110150589884127,
    moon = 83380517901735,
    gem = 112904952151156,
    orbit = 108926136860562,
    radar = 138528222906635,
    swords = 81872698913435,
    skull = 137726256442333,
    flame = 98218034436456,
    cpu = 77549309870247,
    blocks = 72212693357737,
    wand = 82546429942392,
}

local function iconId(name)
    local key = tostring(name or "")
    local id = ICONS[key]
    if id then
        return "rbxassetid://" .. id
    end
    local digits = key:match("^rbxassetid://(%d+)$") or key:match("^(%d+)$")
    if digits then
        return "rbxassetid://" .. digits
    end
    return ""
end

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        o[k] = v
    end
    if parent then
        o.Parent = parent
    end
    return o
end

local function corner(o, r)
    return mk("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function pad(o, t, r, b, l)
    return mk("UIPadding", {
        PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r),
        PaddingBottom = UDim.new(0, b), PaddingLeft = UDim.new(0, l),
    }, o)
end

local function stroke(o, col, tr, th)
    return mk("UIStroke", {
        Color = col or C.line, Thickness = th or 1, Transparency = tr or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, o)
end

local function tw(o, dur, props, style, dir)
    local t = Tw:Create(o, TweenInfo.new(dur or 0.2, style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function call(f, ...)
    if type(f) ~= "function" then
        return
    end
    local ok, err = pcall(f, ...)
    if not ok then
        warn("[Nebula] callback: " .. tostring(err))
    end
end

-- 流光引擎：单循环驱动所有 UIGradient
local Flow = {}
RS.RenderStepped:Connect(function()
    local now = os.clock()
    for i = #Flow, 1, -1 do
        local it = Flow[i]
        local g = it.g
        if g and g.Parent then
            local p = now * it.speed + it.phase
            if it.rot then
                g.Rotation = (p * 42) % 360
            else
                g.Offset = Vector2.new(math.sin(p) * it.amp,
                    math.cos(p * 0.6) * it.amp * 0.35)
            end
        else
            table.remove(Flow, i)
        end
    end
end)

local function flow(g, speed, amp, rot)
    Flow[#Flow + 1] = {
        g = g, speed = speed or 1.2, amp = amp or 0.5,
        phase = math.random() * 6.28, rot = rot == true,
    }
    return g
end

local function grad(o, color, rot)
    return mk("UIGradient", { Color = color or SEQ, Rotation = rot or 0 }, o)
end

local function icon(parent, name, px, color, x, y, z)
    return mk("ImageLabel", {
        Size = UDim2.fromOffset(px, px),
        Position = UDim2.fromOffset(x or 0, y or 0),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Image = iconId(name), ImageColor3 = color or C.text,
        ScaleType = Enum.ScaleType.Fit, ZIndex = z or 26,
    }, parent)
end

-- 分层 bloom 光晕（v3.1 原版：纯 Frame，不依赖贴图）
local function halo(parent, spread, layers, minA, maxA, radius, z, speed)
    local group = {}
    for i = 1, layers do
        local t = i / layers
        local grow = spread * t
        local f = mk("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, grow * 2, 1, grow * 2),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = minA + (maxA - minA) * t,
            BorderSizePixel = 0, ZIndex = z or 6,
        }, parent)
        corner(f, radius + grow)
        local g = grad(f, SEQ, 20 + i * 7)
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.45, 0.55),
            NumberSequenceKeypoint.new(1, 0),
        })
        flow(g, (speed or 0.3) + i * 0.015, 0, true)
        group[#group + 1] = f
    end
    return group
end

-- 卡片斜向扫光
local function shine(card, beam)
    task.spawn(function()
        task.wait(0.4 + math.random() * 2)
        while card.Parent do
            local w = card.AbsoluteSize.X
            if w <= 0 then
                w = 320
            end
            beam.Position = UDim2.fromOffset(-90, -40)
            tw(beam, 1.5, {
                Position = UDim2.fromOffset(w + 40, -40),
            }, Enum.EasingStyle.Quint)
            task.wait(1.55)
            task.wait(2.8 + math.random() * 2.4)
        end
    end)
end

-- 预加载全部 ImageLabel，避免图标迟到/空白
local function preloadIcons(root, onProgress)
    local imgs = {}
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("ImageLabel") and d.Image ~= "" then
            imgs[#imgs + 1] = d
        end
    end
    local n = #imgs
    if n == 0 then
        return
    end
    local done = 0
    local ok = pcall(function()
        CP:PreloadAsync(imgs, function()
            done = done + 1
            if onProgress then
                pcall(onProgress, done / n)
            end
        end)
    end)
    if not ok then
        local ids = {}
        for _, im in ipairs(imgs) do
            ids[#ids + 1] = im.Image
        end
        pcall(function()
            CP:PreloadAsync(ids, function()
                done = done + 1
                if onProgress then
                    pcall(onProgress, done / n)
                end
            end)
        end)
    end
end

--=====================================================================
-- 窗口
--=====================================================================
function Nebula.new(cfg)
    cfg = cfg or {}
    local self = setmetatable({}, Nebula)
    self._tabs, self._alive, self._ready = {}, true, false
    self._visible, self._notifyId, self._anim = false, 0, 0

    local plr = Players.LocalPlayer
    if not plr then
        local deadline = os.clock() + 5
        repeat
            task.wait(0.1)
            plr = Players.LocalPlayer
        until plr or os.clock() > deadline
    end

    local gui = mk("ScreenGui", {
        Name = "NebulaUI", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Global, Enabled = true,
    })

    local containers = {}
    if plr then
        local ok, pg = pcall(function()
            return plr:WaitForChild("PlayerGui", 10)
        end)
        if ok and pg then
            containers[#containers + 1] = pg
        end
    end
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h and h ~= (containers[1]) then
            containers[#containers + 1] = h
        end
    end
    for _, c in ipairs(containers) do
        local old = c:FindFirstChild("NebulaUI")
        if old then
            pcall(function()
                old:Destroy()
            end)
        end
    end
    local placed = false
    for _, c in ipairs(containers) do
        local ok = pcall(function()
            gui.Parent = c
        end)
        if ok and gui.Parent == c then
            placed = true
            break
        end
    end
    if not placed then
        warn("[Nebula] 无法挂载 GUI（没有可用的 PlayerGui / gethui）")
        return self
    end
    self._gui = gui

    local W = cfg.Width or 820
    local H = cfg.Height or 520

    local function viewport()
        local cam = workspace.CurrentCamera
        return cam and cam.ViewportSize or Vector2.new(1280, 720)
    end
    local function fitScale()
        local vp = viewport()
        -- 边距随视口自适应：小屏（手机）不再被 70/140 的固定留白顶死
        local mx = math.min(70, vp.X * 0.08)
        local my = math.min(140, vp.Y * 0.12)
        return math.clamp(math.min((vp.X - mx) / W, (vp.Y - my) / H), 0.32, 1)
    end
    self._fit = fitScale()

    local root = mk("Frame", {
        Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H),
        BackgroundTransparency = 1, Visible = false, ZIndex = 10,
    }, gui)
    self._root = root
    self._scale = mk("UIScale", { Scale = self._fit * 0.94 }, root)

    -- 光晕：v3.1 原版（12 层大范围低透明 bloom + 极慢旋转渐变）
    halo(root, 20, 24, 0.958, 0.994, 22, 6, 0.22)

    -- 霓虹描边外扩
    local edge = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 10, 1, 10), BackgroundTransparency = 1, ZIndex = 9,
    }, root)
    corner(edge, 26)
    stroke(edge, C.a1, 0.9, 4)
    local edge2 = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 22, 1, 22), BackgroundTransparency = 1, ZIndex = 8,
    }, root)
    corner(edge2, 32)
    stroke(edge2, C.a3, 0.97, 8)

    -- 渐变底框 + 窗口
    local border = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ZIndex = 11,
    }, root)
    corner(border, 22)
    flow(grad(border, SEQ, 20), 0.55, 0, true)

    local win = mk("Frame", {
        Name = "Window", Position = UDim2.fromOffset(2, 2),
        Size = UDim2.new(1, -4, 1, -4), BackgroundColor3 = C.win,
        BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 12,
        ClipsDescendants = true,
    }, root)
    corner(win, 20)
    stroke(win, WHITE, 0.94, 1)
    self._win = win

    -- 氛围光球
    local orb = mk("Frame", {
        Size = UDim2.fromOffset(460, 460), Position = UDim2.fromOffset(W - 230, -260),
        BackgroundColor3 = C.a1, BackgroundTransparency = 0.955,
        BorderSizePixel = 0, ZIndex = 13,
    }, win)
    corner(orb, 230)
    local orb2 = mk("Frame", {
        Size = UDim2.fromOffset(380, 380), Position = UDim2.fromOffset(-200, H - 210),
        BackgroundColor3 = C.a2, BackgroundTransparency = 0.965,
        BorderSizePixel = 0, ZIndex = 13,
    }, win)
    corner(orb2, 190)
    local orb3 = mk("Frame", {
        Size = UDim2.fromOffset(260, 260), Position = UDim2.fromOffset(W - 150, H - 130),
        BackgroundColor3 = C.a3, BackgroundTransparency = 0.975,
        BorderSizePixel = 0, ZIndex = 13,
    }, win)
    corner(orb3, 130)

    -- 顶部内侧柔光，增加玻璃质感
    local topGlow = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 130), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ZIndex = 13,
    }, win)
    local tgl = grad(topGlow, ColorSequence.new(WHITE), 90)
    tgl.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.965),
        NumberSequenceKeypoint.new(1, 1),
    })

    --============================== 顶栏 ==============================
    local head = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, ZIndex = 20,
    }, win)

    local dragZone = mk("Frame", {
        Size = UDim2.new(1, -200, 0, 62), BackgroundTransparency = 1,
        Active = true, ZIndex = 20,
    }, head)
    local dragging, dragFrom, startPos = false, nil, nil
    dragZone.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragFrom = input.Position
            startPos = root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging or not self._alive then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - dragFrom
            local vp = viewport()
            -- 限制窗口别被拖出屏幕，永远留一块能抓回来
            local cx = vp.X * 0.5 + startPos.X.Offset + d.X
            local cy = vp.Y * 0.5 + startPos.Y.Offset + d.Y
            cx = math.clamp(cx, 90, vp.X - 90)
            cy = math.clamp(cy, 70, vp.Y - 70)
            root.Position = UDim2.new(0.5, cx - vp.X * 0.5, 0.5, cy - vp.Y * 0.5)
        end
    end)

    -- 品牌：渐变棱形徽标
    local brandGlow = mk("Frame", {
        Size = UDim2.fromOffset(44, 44), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(33, 31), BackgroundColor3 = C.a1,
        BackgroundTransparency = 0.88, BorderSizePixel = 0, Rotation = 45,
        ZIndex = 18,
    }, head)
    corner(brandGlow, 12)
    flow(grad(brandGlow, ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.a1),
        ColorSequenceKeypoint.new(1, C.a3),
    }), 0), 0.3, 0, true)

    local brand = mk("Frame", {
        Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(33, 31), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, Rotation = 45, ZIndex = 21,
    }, head)
    corner(brand, 8)
    flow(grad(brand, SEQ, 15), 0.8, 0.5)

    local brandIn = mk("Frame", {
        Size = UDim2.fromOffset(23, 23), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(33, 31), BackgroundColor3 = C.win2,
        BackgroundTransparency = 0.04, BorderSizePixel = 0, Rotation = 45,
        ZIndex = 22,
    }, head)
    corner(brandIn, 6)
    icon(head, "spark", 13, WHITE, 26.5, 24.5, 23)

    local title = mk("TextLabel", {
        Size = UDim2.new(0, 260, 0, 18), Position = UDim2.fromOffset(58, 12),
        BackgroundTransparency = 1, Text = cfg.Title or "NEBULA",
        Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = WHITE,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21,
    }, head)
    grad(title, ColorSequence.new({
        ColorSequenceKeypoint.new(0, WHITE),
        ColorSequenceKeypoint.new(0.55, C.text),
        ColorSequenceKeypoint.new(1, C.a2),
    }), 0)

    mk("TextLabel", {
        Size = UDim2.new(0, 220, 0, 12), Position = UDim2.fromOffset(58, 30),
        BackgroundTransparency = 1, Text = cfg.Subtitle or "flow interface",
        Font = Enum.Font.Gotham, TextSize = 9.5, TextColor3 = C.sub,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21,
    }, head)

    local live = mk("Frame", {
        Size = UDim2.fromOffset(46, 15), Position = UDim2.fromOffset(58, 44),
        BackgroundColor3 = C.field, BackgroundTransparency = 0.25,
        BorderSizePixel = 0, ZIndex = 21,
    }, head)
    corner(live, 7)
    local ldot = mk("Frame", {
        Size = UDim2.fromOffset(5, 5), Position = UDim2.fromOffset(7, 5),
        BackgroundColor3 = C.ok, BorderSizePixel = 0, ZIndex = 22,
    }, live)
    corner(ldot, 3)
    mk("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(16, 0),
        BackgroundTransparency = 1, Text = "LIVE", Font = Enum.Font.GothamBold,
        TextSize = 8, TextColor3 = C.ok, TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 22,
    }, live)

    local function headBtn(x, ic, hoverCol, cb)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(27, 27), AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, x, 0.5, 0), BackgroundColor3 = C.field,
            BackgroundTransparency = 0.25, Text = "", AutoButtonColor = false,
            BorderSizePixel = 0, ZIndex = 21,
        }, head)
        corner(b, 8)
        local st = stroke(b, C.line, 0.4)
        local im
        if ic then
            im = icon(b, ic, 13, C.sub, 7, 7, 22)
        end
        b.MouseEnter:Connect(function()
            tw(b, 0.15, { BackgroundColor3 = hoverCol, BackgroundTransparency = 0 })
            tw(st, 0.15, { Color = hoverCol, Transparency = 0.2 })
            if im then
                tw(im, 0.15, { ImageColor3 = WHITE })
            end
        end)
        b.MouseLeave:Connect(function()
            tw(b, 0.15, { BackgroundColor3 = C.field, BackgroundTransparency = 0.25 })
            tw(st, 0.15, { Color = C.line, Transparency = 0.4 })
            if im then
                tw(im, 0.15, { ImageColor3 = C.sub })
            end
        end)
        b.MouseButton1Click:Connect(function()
            call(cb)
        end)
        return b
    end

    local fpsLabel = mk("TextLabel", {
        Size = UDim2.fromOffset(64, 14), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -92, 0.5, 0), BackgroundTransparency = 1,
        Text = "-- FPS", Font = Enum.Font.Gotham, TextSize = 9,
        TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 21,
    }, head)

    local closeBtn = headBtn(-20, "close", C.bad)

    -- 顶栏分割流光
    local hline = mk("Frame", {
        Position = UDim2.fromOffset(18, 61), Size = UDim2.new(1, -36, 0, 1),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 19,
    }, win)
    local hlg = flow(grad(hline, SEQ, 0), 0.9, 0.35)
    hlg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.95),
        NumberSequenceKeypoint.new(0.5, 0.35),
        NumberSequenceKeypoint.new(1, 0.95),
    })

    --============================== 标签条（下划线式） ==============================
    local dock = mk("Frame", {
        Position = UDim2.fromOffset(18, 74), Size = UDim2.new(0, 0, 0, 38),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 19,
    }, win)
    self._dock = dock
    mk("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center,
    }, dock)

    local dockLine = mk("Frame", {
        Position = UDim2.fromOffset(18, 113), Size = UDim2.new(1, -36, 0, 1),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 19,
    }, win)
    local dlg = grad(dockLine, ColorSequence.new(C.line), 0)
    dlg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(0.7, 0.82),
        NumberSequenceKeypoint.new(1, 1),
    })

    --============================== 内容区 ==============================
    local area = mk("Frame", {
        Position = UDim2.fromOffset(18, 120), Size = UDim2.new(1, -36, 1, -162),
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 20,
    }, win)
    self._area = area

    --============================== 底栏 ==============================
    local sline = mk("Frame", {
        Position = UDim2.new(0, 18, 1, -38), Size = UDim2.new(1, -36, 0, 1),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 20,
    }, win)
    local slg = flow(grad(sline, SEQ, 0), 1, 0.4)
    slg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.45),
        NumberSequenceKeypoint.new(1, 1),
    })

    self._status = mk("TextLabel", {
        Size = UDim2.new(1, -300, 0, 14), Position = UDim2.new(0, 18, 1, -30),
        BackgroundTransparency = 1, Text = "READY", Font = Enum.Font.Gotham,
        TextSize = 10.5, TextColor3 = C.sub,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21,
    }, win)
    mk("TextLabel", {
        AnchorPoint = Vector2.new(1, 0), Size = UDim2.new(0, 260, 0, 14),
        Position = UDim2.new(1, -18, 1, -30), BackgroundTransparency = 1,
        Text = "launcher bottom-right  ·  v" .. Nebula.Version,
        Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.sub,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 21,
    }, win)

    --============================== 通知层 ==============================
    local layer = mk("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 18),
        Size = UDim2.fromOffset(300, 600), BackgroundTransparency = 1, ZIndex = 200,
    }, gui)
    self._notif = layer
    mk("UIListLayout", {
        Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Top,
    }, layer)

    --============================== 下拉浮层容器 ==============================
    local overlay = mk("Frame", {
        Name = "Overlay", Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1, Active = false, ZIndex = 350,
    }, gui)
    self._overlay = overlay

    --============================== 悬浮球（固定右下角，不拖动） ==============================
    local lroot = mk("Frame", {
        Name = "Launcher", AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -26, 1, -26),
        Size = UDim2.fromOffset(84, 84), BackgroundTransparency = 1,
        Visible = false, ZIndex = 400,
    }, gui)
    self._launcher = lroot
    self._lscale = mk("UIScale", { Scale = 1 }, lroot)
    halo(lroot, 18, 8, 0.78, 0.96, 36, 401, 0.6)

    local lbody = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 402,
    }, lroot)
    local lhover = mk("UIScale", { Scale = 1 }, lbody)

    -- 呼吸脉冲环
    local pulse = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(70, 70), BackgroundTransparency = 1, ZIndex = 403,
    }, lbody)
    corner(pulse, 35)
    local pst = stroke(pulse, C.a2, 0.55, 1.5)
    local pscale = mk("UIScale", { Scale = 1 }, pulse)

    -- 渐变外环
    local lring = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(68, 68), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ZIndex = 405,
    }, lbody)
    corner(lring, 34)
    flow(grad(lring, SEQ, 0), 0.5, 0, true)

    -- 玻璃内芯（点击区）
    local lcore = mk("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(60, 60), BackgroundColor3 = C.win,
        BackgroundTransparency = 0.02, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, ZIndex = 406,
    }, lbody)
    corner(lcore, 30)
    local lst = stroke(lcore, C.line, 0.25)

    -- 顶部高光
    local lgloss = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5),
        Size = UDim2.fromOffset(30, 8), BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 407,
    }, lcore)
    corner(lgloss, 4)

    -- 中央棱形（v3.1 原版：渐变亮面 + 深色内芯，形成棱形环；静止，点击时整体转一圈）
    local ldia = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(44, 44), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, Rotation = 45, ZIndex = 407,
    }, lcore)
    corner(ldia, 12)
    flow(grad(ldia, SEQ, 0), 0.8, 0.45)

    local ldin = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(38, 38), BackgroundColor3 = C.win,
        BackgroundTransparency = 0.02, BorderSizePixel = 0, Rotation = 45,
        ZIndex = 408,
    }, lcore)
    corner(ldin, 10)
    self._ldia, self._ldin = ldia, ldin

    local diaSpin
    self._spinDia = function()
        local r = ldia.Rotation % 360
        ldia.Rotation = r
        ldin.Rotation = r
        if diaSpin then
            diaSpin:Cancel()
        end
        diaSpin = tw(ldia, 0.62, { Rotation = r + 360 }, Enum.EasingStyle.Back)
        tw(ldin, 0.62, { Rotation = r + 360 }, Enum.EasingStyle.Back)
    end

    -- 开启状态小点
    local lbadge = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -12, 0, 12),
        Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.a3,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 409,
    }, lcore)
    corner(lbadge, 4)
    self._lbadge = lbadge

    -- 悬停提示（纯文字，不画胶囊底）
    local ltip = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -6),
        Size = UDim2.fromOffset(64, 14), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 410,
    }, lbody)
    local ttx = mk("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "OPEN",
        Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.a2,
        TextTransparency = 1, ZIndex = 411,
    }, ltip)
    self._lttx = ttx
    self._ltip = ltip

    lcore.MouseEnter:Connect(function()
        tw(lhover, 0.22, { Scale = 1.08 }, Enum.EasingStyle.Quint)
        tw(lst, 0.2, { Transparency = 0, Color = C.a2 })
        tw(ttx, 0.2, { Transparency = 0 })
    end)
    lcore.MouseLeave:Connect(function()
        tw(lhover, 0.22, { Scale = 1 }, Enum.EasingStyle.Quint)
        tw(lst, 0.2, { Transparency = 0.25, Color = C.line })
        tw(ttx, 0.2, { Transparency = 1 })
    end)
    lcore.MouseButton1Click:Connect(function()
        if not self._alive or not self._ready then
            return
        end
        if self._spinDia then
            self._spinDia()
        end
        self:SetVisible(not self._visible)
    end)

    -- 脉冲呼吸
    task.spawn(function()
        while lroot.Parent do
            pscale.Scale = 0.92
            pst.Transparency = 0.25
            tw(pscale, 1.6, { Scale = 1.18 }, Enum.EasingStyle.Sine,
                Enum.EasingDirection.Out)
            tw(pst, 1.6, { Transparency = 1 }, Enum.EasingStyle.Sine,
                Enum.EasingDirection.Out)
            task.wait(2.1)
        end
    end)

    --============================== FPS ==============================
    local frames, acc = 0, 0
    RS.RenderStepped:Connect(function(dt)
        if not self._alive then
            return
        end
        frames = frames + 1
        acc = acc + dt
        if acc >= 0.5 then
            fpsLabel.Text = tostring(math.floor(frames / acc + 0.5)) .. " FPS"
            frames, acc = 0, 0
        end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        self:Destroy()
    end)

    local key = cfg.Keybind or Enum.KeyCode.RightControl
    self._key = key
    UIS.InputBegan:Connect(function(input, gp)
        if gp or not self._alive or not self._ready or self._listening then
            return
        end
        if input.KeyCode == self._key then
            self:SetVisible(not self._visible)
        end
    end)

    -- 视口变化时重新适配缩放
    local cam = workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if not self._alive then
                return
            end
            self._fit = fitScale()
            if self._visible then
                self._scale.Scale = self._fit
            end
        end)
    end

    -- 2 秒兜底：忘了调用 Ready 也能显示
    task.delay(2, function()
        if self._alive and not self._ready then
            self:Ready()
        end
    end)

    print("[Nebula] window built " .. tostring(W) .. "x" .. tostring(H))
    return self
end

--=====================================================================
-- 标签 / 分组 / 控件
--=====================================================================
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

function Nebula:Tab(name, iconName)
    local index = #self._tabs + 1
    local tab = setmetatable({}, Tab)
    tab.ui, tab.name, tab._count = self, name, 0

    local textW = TS:GetTextSize(tostring(name), 12, Enum.Font.Gotham,
        Vector2.new(400, 40)).X
    local bw = math.ceil(textW) + (iconName and 44 or 24)

    local hb = mk("TextButton", {
        Size = UDim2.fromOffset(bw, 34), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        LayoutOrder = index, ZIndex = 21,
    }, self._dock)

    local ind = mk("Frame", {
        Size = UDim2.fromOffset(math.max(14, bw - 28), 2),
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -2), BackgroundColor3 = WHITE,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 24,
    }, hb)
    corner(ind, 1)
    local indG = flow(grad(ind, SEQ, 0), 0.8, 0.4)
    indG.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(1, 0.5),
    })

    local tabIcon
    if iconName then
        tabIcon = icon(hb, iconName, 13, C.sub, 8, 10.5, 23)
    end
    local label = mk("TextLabel", {
        Size = UDim2.new(1, (iconName and -34 or 0), 1, 0),
        Position = UDim2.fromOffset((iconName and 27 or 0), 0),
        BackgroundTransparency = 1, Text = name, Font = Enum.Font.Gotham,
        TextSize = 12, TextColor3 = C.sub,
        TextXAlignment = iconName and Enum.TextXAlignment.Left
            or Enum.TextXAlignment.Center,
        ZIndex = 22,
    }, hb)

    local page = mk("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 4,
        ScrollBarImageColor3 = C.a1, ScrollBarImageTransparency = 0.4,
        CanvasSize = UDim2.new(0, 0, 0, 1),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ClipsDescendants = true, Visible = false, ZIndex = 21,
    }, self._area)

    local function column(x, w)
        local f = mk("Frame", {
            Position = UDim2.new(x, 0, 0, 0), Size = UDim2.new(0.5, w, 0, 0),
            BackgroundTransparency = 1, ZIndex = 21,
        }, page)
        return { f = f, cards = {}, h = 0 }
    end

    tab._page, tab._btn = page, hb
    tab._label, tab._ind, tab._icon = label, ind, tabIcon
    tab._cols = { column(0, -6), column(0.5, -10) }
    tab._cols[2].f.Position = UDim2.new(0.5, 6, 0, 0)

    page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        if self._closeDrop then
            self._closeDrop()
        end
    end)

    hb.MouseButton1Click:Connect(function()
        self:SelectTab(tab)
    end)
    hb.MouseEnter:Connect(function()
        if self.currentTab ~= tab then
            tw(label, 0.15, { TextColor3 = C.text })
            if tabIcon then
                tw(tabIcon, 0.15, { ImageColor3 = C.text })
            end
            tw(ind, 0.15, { BackgroundTransparency = 0.72 })
        end
    end)
    hb.MouseLeave:Connect(function()
        if self.currentTab ~= tab then
            tw(label, 0.15, { TextColor3 = C.sub })
            if tabIcon then
                tw(tabIcon, 0.15, { ImageColor3 = C.sub })
            end
            tw(ind, 0.15, { BackgroundTransparency = 1 })
        end
    end)

    table.insert(self._tabs, tab)
    if #self._tabs == 1 then
        self:SelectTab(tab)
    end
    return tab
end

function Tab:_restack()
    local maxH = 0
    for _, col in ipairs(self._cols) do
        local y = 0
        for _, sec in ipairs(col.cards) do
            sec.card.Position = UDim2.fromOffset(0, y)
            local h = sec.card.Size.Y.Offset
            if h <= 0 then
                h = 54
            end
            y = y + h + 10
            if sec._beam then
                sec._beam.Size = UDim2.fromOffset(46, h + 160)
            end
        end
        col.h = y
        if y > maxH then
            maxH = y
        end
    end
    self._page.CanvasSize = UDim2.new(0, 0, 0, math.max(maxH + 2, 1))
end

function Tab:Section(title, iconName)
    local col = self._cols[(self._count % 2) + 1]
    self._count = self._count + 1

    local accent = ACCENTS[((self._count - 1) % #ACCENTS) + 1]

    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 60), BackgroundColor3 = C.card,
        BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 22,
    }, col.f)
    corner(card, 14)
    local cs = stroke(card, C.line, 0.72)

    -- 底部暗角，让卡片有厚度
    local shade = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.win,
        BorderSizePixel = 0, ZIndex = 22,
    }, card)
    corner(shade, 14)
    local shg = grad(shade, ColorSequence.new(C.win), 90)
    shg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.55, 0.96),
        NumberSequenceKeypoint.new(1, 0.84),
    })

    -- 顶部强调线（按卡片轮换配色）
    local topline = mk("Frame", {
        Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 25,
    }, card)
    local tlg = grad(topline, ColorSequence.new(accent), 0)
    tlg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(0.65, 0.55),
        NumberSequenceKeypoint.new(1, 1),
    })

    local headH = 42

    local beam = mk("Frame", {
        Size = UDim2.fromOffset(46, 220), Position = UDim2.fromOffset(-90, -40),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, Rotation = 20, ZIndex = 23,
    }, card)
    local bg = grad(beam, ColorSequence.new(WHITE), 0)
    bg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.8),
        NumberSequenceKeypoint.new(1, 1),
    })
    shine(card, beam)

    -- 标题图标：配色强调块
    local tile, tileG
    if iconName then
        tile = mk("Frame", {
            Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(14, 9),
            BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 24,
        }, card)
        corner(tile, 7)
        tileG = grad(tile, ColorSequence.new({
            ColorSequenceKeypoint.new(0, accent),
            ColorSequenceKeypoint.new(1, C.a2),
        }), 135)
        tileG.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.72),
            NumberSequenceKeypoint.new(1, 0.9),
        })
        local tst = stroke(tile, accent, 0.7)
        icon(tile, iconName, 14, WHITE, 5, 5, 25)
        tile.MouseEnter:Connect(function()
            tw(tileG, 0.18, { Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.5),
                NumberSequenceKeypoint.new(1, 0.75),
            }) })
            tw(tst, 0.18, { Transparency = 0.35 })
        end)
        tile.MouseLeave:Connect(function()
            tw(tileG, 0.18, { Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.72),
                NumberSequenceKeypoint.new(1, 0.9),
            }) })
            tw(tst, 0.18, { Transparency = 0.7 })
        end)
    end

    mk("TextLabel", {
        Size = UDim2.new(1, iconName and -92 or -34, 0, 18),
        Position = UDim2.fromOffset(iconName and 46 or 15, 10),
        BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold,
        TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 25,
    }, card)

    -- 右侧小渐变短杠
    local dash = mk("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0, 21),
        Size = UDim2.fromOffset(22, 2), BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 25,
    }, card)
    corner(dash, 1)
    flow(grad(dash, SEQ, 0), 0.9, 0.5)

    local div = mk("Frame", {
        Position = UDim2.fromOffset(14, headH - 1), Size = UDim2.new(1, -28, 0, 1),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 23,
    }, card)
    local dg = grad(div, ColorSequence.new({
        ColorSequenceKeypoint.new(0, accent),
        ColorSequenceKeypoint.new(1, C.a2),
    }), 0)
    dg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.6),
        NumberSequenceKeypoint.new(1, 1),
    })

    card.MouseEnter:Connect(function()
        tw(card, 0.2, { BackgroundColor3 = C.card2 })
        tw(cs, 0.2, { Transparency = 0.25, Color = accent })
        tw(tlg, 0.2, { Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.65, 0.35),
            NumberSequenceKeypoint.new(1, 0.85),
        }) })
    end)
    card.MouseLeave:Connect(function()
        tw(card, 0.2, { BackgroundColor3 = C.card })
        tw(cs, 0.2, { Transparency = 0.72, Color = C.line })
        tw(tlg, 0.2, { Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(0.65, 0.55),
            NumberSequenceKeypoint.new(1, 1),
        }) })
    end)

    local sec = setmetatable({}, Section)
    sec.card, sec._tab, sec._y, sec._beam = card, self, 50, beam
    sec._tile, sec._tileG = tile, tileG
    col.cards[#col.cards + 1] = sec
    sec:_sync()
    return sec
end

function Section:_sync()
    local h = math.max(60, self._y - 9 + 14)
    self.card.Size = UDim2.new(1, 0, 0, h)
    self._tab:_restack()
end

function Section:_slot(h)
    local row = mk("Frame", {
        Size = UDim2.new(1, -30, 0, h), Position = UDim2.fromOffset(15, self._y),
        BackgroundTransparency = 1, ZIndex = 24,
    }, self.card)
    self._y = self._y + h + 9
    self:_sync()
    return row
end

function Section:Label(text)
    local row = self:_slot(17)
    mk("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 25,
    }, row)
end

function Section:Toggle(text, default, callback)
    local on = default == true
    local row = self:_slot(32)
    mk("TextLabel", {
        Size = UDim2.new(1, -66, 1, 0), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 25,
    }, row)
    local glow = mk("Frame", {
        Size = UDim2.fromOffset(52, 30), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -21, 0.5, 0), BackgroundColor3 = C.a1,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 24,
    }, row)
    corner(glow, 15)
    local track = mk("TextButton", {
        Size = UDim2.fromOffset(42, 24), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = C.field,
        Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 25,
    }, row)
    corner(track, 12)
    local st = stroke(track, C.line, 0.4)
    local fill = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 26,
    }, track)
    corner(fill, 12)
    grad(fill, ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.a1),
        ColorSequenceKeypoint.new(1, C.a2),
    }), 0)
    local knob = mk("Frame", {
        Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = C.sub, BorderSizePixel = 0, ZIndex = 27,
    }, track)
    corner(knob, 9)
    stroke(knob, WHITE, 0.55)

    local function paint(anim)
        local d = anim and 0.18 or 0
        tw(track, d, { BackgroundColor3 = on and C.a1 or C.field })
        tw(fill, d, { BackgroundTransparency = on and 0.12 or 1 })
        tw(glow, d, { BackgroundTransparency = on and 0.86 or 1 })
        tw(knob, d, { Position = UDim2.fromOffset(on and 21 or 3, 3),
            BackgroundColor3 = on and WHITE or C.sub })
        tw(st, d, { Color = on and C.a2 or C.line,
            Transparency = on and 0.15 or 0.4 })
    end
    paint(false)
    track.MouseButton1Click:Connect(function()
        on = not on
        paint(true)
        call(callback, on)
    end)
end

function Section:Slider(text, min, max, default, callback)
    min, max = tonumber(min) or 0, tonumber(max) or 100
    if max <= min then
        max = min + 1
    end
    local v = math.clamp(tonumber(default) or min, min, max)
    local row = self:_slot(44)
    mk("TextLabel", {
        Size = UDim2.new(1, -64, 0, 15), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 25,
    }, row)
    local pill = mk("Frame", {
        Size = UDim2.fromOffset(46, 17), AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0), BackgroundColor3 = C.field,
        BorderSizePixel = 0, ZIndex = 25,
    }, row)
    corner(pill, 5)
    local pst = stroke(pill, C.line, 0.5)
    local out = mk("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
        Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.a2,
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 26,
    }, pill)

    local track = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromOffset(0, 27),
        BackgroundColor3 = C.field, Active = true, BorderSizePixel = 0, ZIndex = 25,
    }, row)
    corner(track, 4)
    stroke(track, C.line, 0.7)
    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ZIndex = 26,
    }, track)
    corner(fill, 4)
    grad(fill, ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.a1),
        ColorSequenceKeypoint.new(0.5, C.a2),
        ColorSequenceKeypoint.new(1, C.a3),
    }), 0)
    local kglow = mk("Frame", {
        Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C.a2,
        BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = 26,
    }, track)
    corner(kglow, 13)
    local knob = mk("Frame", {
        Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ZIndex = 27,
    }, track)
    corner(knob, 8)
    stroke(knob, C.a2, 0.15, 2)

    local function paint()
        local a = (v - min) / (max - min)
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        kglow.Position = UDim2.new(a, 0, 0.5, 0)
        out.Text = tostring(math.floor(v + 0.5))
    end
    paint()

    local dragging = false
    local function update(input)
        local a = (input.Position.X - track.AbsolutePosition.X)
            / math.max(track.AbsoluteSize.X, 1)
        a = math.clamp(a, 0, 1)
        local val = math.clamp(math.floor(min + (max - min) * a + 0.5), min, max)
        if val ~= v then
            v = val
            paint()
            call(callback, v)
        end
    end
    track.InputBegan:Connect(function(input)
        if not self._tab.ui._visible then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            tw(pill, 0.15, { Size = UDim2.fromOffset(48, 19) })
            tw(pst, 0.15, { Transparency = 0.1, Color = C.a2 })
            update(input)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            update(input)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if not dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            tw(pill, 0.15, { Size = UDim2.fromOffset(46, 17) })
            tw(pst, 0.15, { Transparency = 0.5, Color = C.line })
        end
    end)
end

function Section:Button(text, callback, iconName)
    local row = self:_slot(32)
    local btn = mk("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.field, Text = "",
        AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 25,
    }, row)
    corner(btn, 9)
    local st = stroke(btn, C.line, 0.35)
    local glow = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 26,
    }, btn)
    corner(glow, 9)
    grad(glow, SEQ, 20)
    if iconName then
        icon(btn, iconName, 14, C.a2, 11, 9, 27)
    end
    mk("TextLabel", {
        Size = UDim2.new(1, iconName and -60 or -36, 1, 0),
        Position = UDim2.fromOffset(iconName and 31 or 0, 0),
        BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = C.text,
        TextXAlignment = iconName and Enum.TextXAlignment.Left
            or Enum.TextXAlignment.Center,
        ZIndex = 27,
    }, btn)
    local arrow = icon(btn, "arrow", 12, C.sub, 1, 0, 27)
    arrow.AnchorPoint = Vector2.new(1, 0.5)
    arrow.Position = UDim2.new(1, -10, 0.5, 0)

    local sc = mk("UIScale", { Scale = 1 }, btn)
    btn.MouseEnter:Connect(function()
        tw(glow, 0.18, { BackgroundTransparency = 0.88 })
        tw(st, 0.18, { Transparency = 0, Color = C.a2 })
        tw(arrow, 0.18, { Position = UDim2.new(1, -14, 0.5, 0) })
    end)
    btn.MouseLeave:Connect(function()
        tw(glow, 0.18, { BackgroundTransparency = 1 })
        tw(st, 0.18, { Transparency = 0.35, Color = C.line })
        tw(arrow, 0.18, { Position = UDim2.new(1, -10, 0.5, 0) })
    end)
    btn.MouseButton1Down:Connect(function()
        tw(sc, 0.08, { Scale = 0.97 })
    end)
    btn.MouseButton1Up:Connect(function()
        tw(sc, 0.14, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    btn.MouseButton1Click:Connect(function()
        call(callback)
    end)
end

function Section:Dropdown(text, options, default, callback)
    options = options or {}
    local ui = self._tab.ui
    local val = default or options[1]
    local row = self:_slot(32)
    local hb = mk("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.field, Text = "",
        AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 25,
    }, row)
    corner(hb, 9)
    local hst = stroke(hb, C.line, 0.35)
    mk("TextLabel", {
        Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromOffset(11, 0),
        BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham,
        TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 26,
    }, hb)
    local cur = mk("TextLabel", {
        Size = UDim2.new(0.42, -28, 1, 0), AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -24, 0, 0), BackgroundTransparency = 1,
        Text = tostring(val), Font = Enum.Font.GothamBold, TextSize = 10,
        TextColor3 = C.a2, TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 26,
    }, hb)
    local caret = icon(hb, "down", 12, C.sub, 1, 0, 26)
    caret.AnchorPoint = Vector2.new(1, 0.5)
    caret.Position = UDim2.new(1, -9, 0.5, 0)

    local list, open = nil, false
    local anim, lstStroke, items, ticks = nil, nil, {}, {}
    local token = 0

    local function close()
        if not open then
            return
        end
        open = false
        token = token + 1
        local my = token
        tw(caret, 0.2, { Rotation = 0 })
        tw(hst, 0.2, { Color = C.line, Transparency = 0.35 })
        if list then
            tw(anim, 0.12, { Scale = 0.94 * ui._fit })
            tw(list, 0.12, { BackgroundTransparency = 1 })
            if lstStroke then
                tw(lstStroke, 0.12, { Transparency = 1 })
            end
            for _, it in ipairs(items) do
                tw(it, 0.1, { TextTransparency = 1 })
                if it:FindFirstChildOfClass("ImageLabel") then
                    tw(it:FindFirstChildOfClass("ImageLabel"), 0.1,
                        { ImageTransparency = 1 })
                end
            end
            task.delay(0.14, function()
                if token == my and not open and list then
                    list.Visible = false
                end
            end)
        end
        if ui._closeDrop == close then
            ui._closeDrop = nil
        end
    end

    local function build()
        if list then
            return
        end
        local n = #options
        -- 改为可滚动列表：选项多时不再无限拉高
        list = mk("ScrollingFrame", {
            Size = UDim2.new(0, 140, 0, n * 27 + 8),
            CanvasSize = UDim2.new(0, 0, 0, n * 27 + 8),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = 3, ScrollBarImageColor3 = C.line,
            ScrollBarImageTransparency = 0.3, ScrollingEnabled = true,
            BackgroundColor3 = C.field, BackgroundTransparency = 1,
            BorderSizePixel = 0, Visible = false, ZIndex = 351,
        }, ui._overlay)
        corner(list, 9)
        lstStroke = stroke(list, C.line, 1)
        pad(list, 4, 4, 4, 4)
        mk("UIListLayout", {
            Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder,
        }, list)
        anim = mk("UIScale", { Scale = 0.92 }, list)
        for i, opt in ipairs(options) do
            local item = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.a1,
                BackgroundTransparency = 1, Text = tostring(opt),
                Font = Enum.Font.Gotham, TextSize = 10.5, TextColor3 = C.sub,
                TextTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false,
                BorderSizePixel = 0, LayoutOrder = i, ZIndex = 352,
            }, list)
            corner(item, 7)
            pad(item, 0, 26, 0, 9)
            local tick = icon(item, "check", 11, C.a2, 0, 0, 353)
            ticks[#ticks + 1] = tick
            tick.AnchorPoint = Vector2.new(1, 0.5)
            tick.Position = UDim2.new(1, -8, 0.5, 0)
            tick.ImageTransparency = 1
            items[#items + 1] = item
            item.MouseEnter:Connect(function()
                tw(item, 0.12, { BackgroundTransparency = 0.82, TextColor3 = C.text })
            end)
            item.MouseLeave:Connect(function()
                tw(item, 0.12, { BackgroundTransparency = 1, TextColor3 = C.sub })
            end)
            item.MouseButton1Click:Connect(function()
                val = opt
                cur.Text = tostring(opt)
                for j, o2 in ipairs(options) do
                    if ticks[j] then
                        ticks[j].ImageTransparency = (o2 == val) and 0 or 1
                    end
                end
                close()
                call(callback, opt)
            end)
        end
    end

    local function place()
        -- Overlay 挂在 ScreenGui 下（不受窗口 UIScale 影响），
        -- 所以这里用 list 自己的 UIScale 跟随窗口缩放，尺寸按 1/fit 反向补偿。
        local fit = (ui._fit and ui._fit > 0) and ui._fit or 1
        local w = math.max(hb.AbsoluteSize.X, 120)
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
            or Vector2.new(1280, 720)
        local full = #options * 27 + 8
        local h = math.min(full, math.max(96, vp.Y - 16))
        list.Size = UDim2.new(0, w / fit, 0, h / fit)
        local base = ui._overlay.AbsolutePosition
        local x = hb.AbsolutePosition.X - base.X
        local y = hb.AbsolutePosition.Y - base.Y + hb.AbsoluteSize.Y + 4
        if y + h > vp.Y - 6 then
            y = hb.AbsolutePosition.Y - base.Y - h - 4
        end
        x = math.clamp(x, 4, math.max(4, vp.X - w - 4))
        y = math.max(4, y)
        list.Position = UDim2.fromOffset(x, y)
        return x, y
    end

    local function openList()
        if ui._closeDrop and ui._closeDrop ~= close then
            ui._closeDrop()
        end
        ui._closeDrop = close
        build()
        token = token + 1
        local my = token
        open = true

        list.BackgroundTransparency = 1
        if lstStroke then
            lstStroke.Transparency = 1
        end
        anim.Scale = 0.92 * ui._fit
        list.CanvasPosition = Vector2.new(0, 0)
        for i, it in ipairs(items) do
            it.TextTransparency = 1
            it.BackgroundTransparency = 1
            if ticks[i] then
                ticks[i].ImageTransparency = 1
            end
        end

        local x, y = place()
        local finalPos = UDim2.fromOffset(x, y)
        list.Visible = true
        list.Position = UDim2.fromOffset(x, y - 6)
        tw(anim, 0.22, { Scale = ui._fit }, Enum.EasingStyle.Quint)
        tw(list, 0.18, { BackgroundTransparency = 0, Position = finalPos },
            Enum.EasingStyle.Quint)
        if lstStroke then
            tw(lstStroke, 0.18, { Transparency = 0.15 })
        end
        tw(caret, 0.25, { Rotation = 180 }, Enum.EasingStyle.Back)
        tw(hst, 0.2, { Color = C.a2, Transparency = 0.1 })
        for i, it in ipairs(items) do
            task.delay((i - 1) * 0.025, function()
                if token == my and open and it.Parent then
                    tw(it, 0.16, { TextTransparency = 0 })
                    if ticks[i] then
                        ticks[i].ImageTransparency = (options[i] == val) and 0 or 1
                    end
                end
            end)
        end
    end

    hb.MouseButton1Click:Connect(function()
        if open then
            close()
        else
            openList()
        end
    end)
end

function Section:Textbox(text, placeholder, default, callback)
    local row = self:_slot(58)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 15), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 25,
    }, row)
    local bglow = mk("Frame", {
        Size = UDim2.new(1, 6, 0, 38), Position = UDim2.fromOffset(-3, 19),
        BackgroundColor3 = C.a2, BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 24,
    }, row)
    corner(bglow, 11)
    local box = mk("TextBox", {
        Size = UDim2.new(1, 0, 0, 32), Position = UDim2.fromOffset(0, 22),
        BackgroundColor3 = C.field, Text = default or "",
        PlaceholderText = placeholder or "", PlaceholderColor3 = Color3.fromRGB(86, 94, 120),
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        BorderSizePixel = 0, ZIndex = 25,
    }, row)
    corner(box, 9)
    pad(box, 0, 11, 0, 11)
    local st = stroke(box, C.line, 0.4)
    box.Focused:Connect(function()
        tw(st, 0.15, { Transparency = 0, Color = C.a2 })
        tw(bglow, 0.2, { BackgroundTransparency = 0.87 })
    end)
    box.FocusLost:Connect(function(enter)
        tw(st, 0.15, { Transparency = 0.4, Color = C.line })
        tw(bglow, 0.2, { BackgroundTransparency = 1 })
        call(callback, box.Text, enter)
    end)
end

function Section:Keybind(text, default, callback)
    local ui = self._tab.ui
    local key = default or Enum.KeyCode.RightShift
    local listening = false
    local row = self:_slot(32)
    mk("TextLabel", {
        Size = UDim2.new(1, -100, 1, 0), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 25,
    }, row)
    local btn = mk("TextButton", {
        Size = UDim2.fromOffset(88, 26), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = C.field,
        Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 25,
    }, row)
    corner(btn, 7)
    local st = stroke(btn, C.line, 0.35)
    icon(btn, "keyboard", 12, C.sub, 9, 7, 26)
    local kl = mk("TextLabel", {
        Size = UDim2.new(1, -26, 1, 0), Position = UDim2.fromOffset(23, 0),
        BackgroundTransparency = 1, Text = key.Name, Font = Enum.Font.GothamBold,
        TextSize = 9, TextColor3 = C.sub,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 26,
    }, btn)
    btn.MouseButton1Click:Connect(function()
        listening = true
        ui._listening = true
        kl.Text = "..."
        tw(st, 0.15, { Transparency = 0, Color = C.a2 })
    end)
    UIS.InputBegan:Connect(function(input)
        if not listening or input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        listening = false
        ui._listening = false
        key = input.KeyCode
        kl.Text = key.Name
        tw(st, 0.15, { Transparency = 0.35, Color = C.line })
        call(callback, key)
    end)
end

--=====================================================================
-- 对外方法
--=====================================================================
function Nebula:SelectTab(target)
    if not target then
        return
    end
    self.currentTab = target
    for _, tab in ipairs(self._tabs) do
        local on = tab == target
        tab._page.Visible = on
        tw(tab._label, 0.2, {
            TextColor3 = on and WHITE or C.sub,
            Position = UDim2.fromOffset(tab._icon and 27 or 0, on and -1 or 0),
        })
        tw(tab._ind, 0.2, { BackgroundTransparency = on and 0 or 1 })
        if tab._icon then
            tw(tab._icon, 0.2, { ImageColor3 = on and C.a2 or C.sub })
        end
    end
    if self._closeDrop then
        self._closeDrop()
    end
end

function Nebula:_launcherState(open)
    if self._lttx then
        self._lttx.Text = open and "CLOSE" or "OPEN"
        tw(self._lttx, 0.2, { TextColor3 = open and C.a3 or C.a2 })
    end
    if self._lbadge then
        tw(self._lbadge, 0.25, { BackgroundTransparency = open and 0 or 1 })
    end
end

function Nebula:SetVisible(v)
    if not self._alive then
        return
    end
    v = v and true or false
    if not self._ready then
        if v then
            self:Ready()
        end
        return
    end
    if v == self._visible then
        return
    end
    self._visible = v
    self._anim = self._anim + 1
    local token = self._anim

    if v then
        self._root.Visible = true
        self._scale.Scale = self._fit * 0.9
        tw(self._scale, 0.3, { Scale = self._fit }, Enum.EasingStyle.Quint)
    else
        tw(self._scale, 0.16, { Scale = self._fit * 0.92 })
        task.delay(0.17, function()
            if not self._alive or self._anim ~= token or self._visible then
                return
            end
            self._root.Visible = false
        end)
        if self._closeDrop then
            self._closeDrop()
        end
    end
    self:_launcherState(v)
end

-- 立即显示窗口与右下角悬浮球，图标在后台静默预加载
function Nebula:Ready()
    if self._ready or not self._alive or not self._gui then
        return
    end
    self._ready = true
    self._root.Visible = true
    self._launcher.Visible = true
    self._visible = true
    self._scale.Scale = self._fit * 0.94
    tw(self._scale, 0.35, { Scale = self._fit }, Enum.EasingStyle.Quint)
    self._lscale.Scale = 0.6
    tw(self._lscale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
    self:_launcherState(true)
    self:SetStatus("READY")
    print("[Nebula] ready")
    task.spawn(function()
        preloadIcons(self._gui)
    end)
end

function Nebula:SetStatus(text)
    if self._status then
        self._status.Text = tostring(text)
    end
end

function Nebula:SetKeybind(k)
    if typeof(k) == "EnumItem" and k.EnumType == Enum.KeyCode then
        self._key = k
    end
end

function Nebula:Notify(title, message, duration)
    if not self._alive or not self._notif then
        return
    end
    self._notifyId = self._notifyId + 1

    -- 最多同时显示 4 条通知，超出先清掉最早的一条
    local alive = {}
    for _, c in ipairs(self._notif:GetChildren()) do
        if c:IsA("Frame") then
            alive[#alive + 1] = c
        end
    end
    if #alive >= 4 then
        table.sort(alive, function(a, b)
            return (a.LayoutOrder or 0) < (b.LayoutOrder or 0)
        end)
        for i = 1, #alive - 3 do
            alive[i]:Destroy()
        end
    end

    local toast = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C.win2, BorderSizePixel = 0,
        LayoutOrder = self._notifyId, ZIndex = 201,
    }, self._notif)
    corner(toast, 11)
    stroke(toast, C.line, 0.3)
    pad(toast, 10, 12, 10, 12)

    local accent = mk("Frame", {
        Size = UDim2.new(0, 2, 1, -16), Position = UDim2.fromOffset(0, 8),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 202,
    }, toast)
    corner(accent, 1)
    flow(grad(accent, SEQ, 90), 0.8, 0, true)

    local tile = mk("Frame", {
        Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(8, 1),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 202,
    }, toast)
    corner(tile, 8)
    flow(grad(tile, SEQ, 0), 0.7, 0.4)
    icon(tile, "bolt", 14, WHITE, 6, 6, 203)

    local body = mk("Frame", {
        Size = UDim2.new(1, -44, 0, 0), Position = UDim2.fromOffset(44, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 202,
    }, toast)
    mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, body)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 15), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Text = title or "NEBULA",
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 203,
    }, body)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 12), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Text = message or "", Font = Enum.Font.Gotham,
        TextSize = 9, TextColor3 = C.sub, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 203,
    }, body)

    local sc = mk("UIScale", { Scale = 0.92 }, toast)
    tw(sc, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)

    task.delay(duration or 4, function()
        if not toast.Parent then
            return
        end
        tw(toast, 0.22, { BackgroundTransparency = 1 })
        for _, d in ipairs(toast:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                tw(d, 0.22, { TextTransparency = 1 })
            elseif d:IsA("ImageLabel") then
                tw(d, 0.22, { ImageTransparency = 1 })
            elseif d:IsA("Frame") then
                tw(d, 0.22, { BackgroundTransparency = 1 })
            elseif d:IsA("UIStroke") then
                tw(d, 0.22, { Transparency = 1 })
            end
        end
        task.delay(0.3, function()
            if toast.Parent then
                toast:Destroy()
            end
        end)
    end)
end

function Nebula:Destroy()
    if not self._alive then
        return
    end
    self._alive = false
    self._ready = false
    self._visible = false
    if self._gui then
        self._gui:Destroy()
    end
end

--=====================================================================
-- 内置示例（执行文件即自动运行）
--=====================================================================
function Nebula.Demo(cfg)
    cfg = cfg or {}
    print("[Nebula] building demo...")
    local ui = Nebula.new({
        Title = cfg.Title or "NEBULA",
        Subtitle = cfg.Subtitle or "flow interface · demo",
        Width = 820, Height = 520,
    })
    if not ui._dock then
        return ui
    end

    local home = ui:Tab("Home", "home")
    local prof = home:Section("Profile", "user")
    prof:Label("Signed in as " ..
        tostring(Players.LocalPlayer and Players.LocalPlayer.Name or "player"))
    prof:Toggle("Stream Proof", true, function(v)
        ui:SetStatus(v and "STREAM PROOF · ON" or "STREAM PROOF · OFF")
    end)
    prof:Button("Copy UserId", function()
        local id = "NEBULA-" ..
            tostring(Players.LocalPlayer and Players.LocalPlayer.UserId or 0)
        if type(setclipboard) == "function" then
            pcall(setclipboard, id)
        end
        ui:Notify("Copied", id, 3)
    end, "save")

    local perf = home:Section("Performance", "speed")
    perf:Slider("UI Scale", 80, 140, 100, function(v)
        ui:SetStatus("UI SCALE · " .. tostring(math.floor(v + 0.5)) .. "%")
    end)
    perf:Slider("FPS Cap", 30, 360, 144, function(v)
        ui:SetStatus("FPS CAP · " .. tostring(math.floor(v + 0.5)))
    end)
    perf:Toggle("Low Latency", true, function(v)
        ui:SetStatus(v and "LOW LATENCY · ON" or "LOW LATENCY · OFF")
    end)
    perf:Dropdown("Render Mode", { "Auto", "GPU", "CPU" }, "Auto", function(v)
        ui:Notify("Renderer", "Switched to " .. tostring(v), 2.5)
    end)

    local news = home:Section("Changelog", "spark")
    news:Label("v4 · icon preload before reveal")
    news:Label("v4 · fixed launcher at bottom-right")
    news:Label("v4 · tap launcher to open / close")
    news:Label("Drag header · RC also toggles")

    local quick = home:Section("Quick Actions", "bolt")
    quick:Toggle("Auto Execute", false, function(v)
        ui:SetStatus(v and "AUTO EXECUTE · ON" or "AUTO EXECUTE · OFF")
    end)
    quick:Toggle("Silent Mode", false, function(v)
        ui:SetStatus(v and "SILENT MODE · ON" or "SILENT MODE · OFF")
    end)
    quick:Button("Copy JobId", function()
        if type(setclipboard) == "function" then
            pcall(setclipboard, tostring(game.JobId))
        end
        ui:Notify("JobId", tostring(game.JobId), 3)
    end, "code")
    quick:Keybind("Toggle Key", Enum.KeyCode.RightControl, function(k)
        ui:SetKeybind(k)
        ui:SetStatus("TOGGLE KEY · " .. k.Name)
    end)

    local combat = ui:Tab("Combat", "aim")
    local aim = combat:Section("Aim Assist", "focus")
    aim:Toggle("Enabled", false, function(v)
        ui:Notify("Aim Assist", v and "Activated." or "Deactivated.", 2.5)
    end)
    aim:Slider("FOV", 10, 360, 120)
    aim:Slider("Smoothness", 1, 100, 55)
    aim:Slider("Sensitivity", 1, 100, 70)
    aim:Dropdown("Hitbox", { "Head", "Torso", "Nearest" }, "Head")
    aim:Keybind("Aim Key", Enum.KeyCode.RightShift, function(k)
        ui:SetStatus("AIM KEY · " .. k.Name)
    end)

    local vis = combat:Section("Visuals", "eye")
    vis:Toggle("Box ESP", true)
    vis:Toggle("Skeleton", false)
    vis:Toggle("Chams", true)
    vis:Slider("Max Distance", 50, 2000, 800)
    vis:Dropdown("Highlight", { "Neon", "Glass", "Outline" }, "Neon")
    vis:Label("ESP rendering is stream-safe.")

    local gun = combat:Section("Weapon", "gamepad")
    gun:Toggle("Auto Fire", false)
    gun:Slider("Fire Rate", 1, 30, 12)
    gun:Dropdown("Priority", { "Closest", "Lowest HP", "Crosshair" }, "Closest")
    gun:Button("Reset Weapon", function()
        ui:SetStatus("WEAPON RESET")
    end, "refresh")

    local conf = ui:Tab("Config", "tune")
    local cloud = conf:Section("Cloud Save", "cloud")
    cloud:Textbox("Profile Name", "my_profile", "default", function(text)
        ui:Notify("Profile", "Saved as " .. tostring(text), 3)
    end)
    cloud:Dropdown("Region", { "Asia", "EU", "US" }, "Asia")
    cloud:Toggle("Auto Sync", true)
    cloud:Button("Upload Config", function()
        ui:Notify("Upload", "Config pushed to cloud.", 3)
    end, "upload")
    cloud:Button("Reload Demo", function()
        ui:Destroy()
        task.defer(function()
            Nebula.Demo(cfg)
        end)
    end, "refresh")

    local look = conf:Section("Interface", "palette")
    look:Dropdown("Accent", { "Nebula", "Cyan", "Magenta", "Lime" }, "Nebula", function(v)
        ui:SetStatus("ACCENT · " .. tostring(v))
    end)
    look:Toggle("Blur Backdrop", false, function(v)
        ui:SetStatus(v and "BACKDROP · ON" or "BACKDROP · OFF")
    end)
    look:Toggle("Compact Cards", false, function(v)
        ui:SetStatus(v and "CARDS · COMPACT" or "CARDS · NORMAL")
    end)
    look:Slider("Dock Padding", 4, 20, 8, function(v)
        ui:SetStatus("DOCK PADDING · " .. tostring(math.floor(v + 0.5)))
    end)

    local about = conf:Section("About", "verified")
    about:Label("NEBULA UI v" .. Nebula.Version)
    about:Label("Flow-lit interface · built for executors")
    about:Button("Copy Loadstring", function()
        local s = 'loadstring(game:HttpGet("https://example.com/nebula.lua"))()'
        if type(setclipboard) == "function" then
            pcall(setclipboard, s)
        end
        ui:Notify("Copied", "Loadstring copied.", 3)
    end, "code")
    about:Button("Close Interface", function()
        ui:Destroy()
    end, "close")

    ui:SetStatus("DEMO READY")

    -- 关键：预加载完图标后再显示窗口与悬浮球
    ui:Ready()

    task.delay(0.9, function()
        ui:Notify("NEBULA",
            "Demo loaded. Tap the bottom-right launcher to toggle the window.", 5)
    end)
    return ui
end

local noDemo = false
if type(getgenv) == "function" then
    local ok, flag = pcall(function()
        return getgenv().NebulaNoDemo
    end)
    if ok then
        noDemo = flag == true
    end
end

if not noDemo then
    task.defer(function()
        local ok, err = pcall(Nebula.Demo)
        if not ok then
            warn("[Nebula] demo failed: " .. tostring(err))
        end
    end)
end

return Nebula


