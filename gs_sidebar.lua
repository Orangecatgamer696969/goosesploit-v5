--[[
    gs_sidebar.lua — Quick-Action Sidebar
    build(env) → returns { gui, set_open, is_open }
    env: { root, C, rt, mk, corner, stroke, pad, tween, shimmer, shadow, ts, IS_MOB, cmd_exec }
--]]

local function build(env)
    local root   = env.root
    local C      = env.C
    local rt     = env.rt
    local mk     = env.mk
    local corner = env.corner
    local stroke = env.stroke
    local pad    = env.pad
    local tween  = env.tween
    local shadow = env.shadow
    local shimmer = env.shimmer
    local IS_MOB = env.IS_MOB
    local exec   = env.cmd_exec  -- function(name, ...args)

    local SB_W = IS_MOB and 220 or 205
    local _open = false

    local gui = mk('ScreenGui', {
        Name = 'goosesploit_sidebar', ResetOnSpawn = false,
        DisplayOrder = 996, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, root)

    local panel = mk('Frame', {
        Name = 'panel',
        Size = UDim2.new(0, SB_W, 1, -8),
        Position = UDim2.new(0, -(SB_W + 16), 0, 4),
        BackgroundColor3 = C.bg1, BorderSizePixel = 0,
    }, gui)
    corner(16, panel)
    stroke(C.border, 1.5, panel)
    shadow(panel, 18, 0.42)
    rt(panel, 'BackgroundColor3', 'bg1')
    shimmer(panel, C.accent, C.accent2)

    -- Header
    local hdr = mk('Frame', {
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, panel)
    corner(16, hdr)
    mk('Frame', {
        Size = UDim2.new(1, 0, 0.5, 0),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, hdr)
    rt(hdr, 'BackgroundColor3', 'bg2')

    mk('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.bg3),
            ColorSequenceKeypoint.new(1, C.bg2),
        }),
        Rotation = 90,
    }, hdr)

    mk('TextLabel', {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = 'Quick Actions',
        Font = Enum.Font.GothamBold,
        TextSize = IS_MOB and 13 or 14,
        TextColor3 = C.accent2,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
    }, hdr)

    -- Shortcuts definition
    local shorts = {
        {label = 'Fly',        cmd = {'fly'},                 col = Color3.fromRGB(100,160,255)},
        {label = 'High Jump',  cmd = {'jumppower', '100'},    col = Color3.fromRGB(80,220,120)},
        {label = 'Speed x3',   cmd = {'speed', '50'},         col = Color3.fromRGB(255,190,50)},
        {label = 'Noclip',     cmd = {'noclip'},              col = Color3.fromRGB(180,120,255)},
        {label = 'Spin',       cmd = {'spin'},                col = Color3.fromRGB(255,100,100)},
        {label = 'Fullbright', cmd = {'fullbright'},          col = Color3.fromRGB(255,240,130)},
        {label = 'ESP',        cmd = {'esp'},                 col = Color3.fromRGB(255,80,80)},
        {label = 'God Mode',   cmd = {'god'},                 col = Color3.fromRGB(80,220,120)},
        {label = 'Invisible',  cmd = {'invisible'},           col = Color3.fromRGB(130,180,255)},
        {label = 'Unfly',      cmd = {'unfly'},               col = Color3.fromRGB(180,60,60)},
        {label = 'Reset WS',   cmd = {'speed', '16'},         col = Color3.fromRGB(130,130,130)},
        {label = 'Rejoin',     cmd = {'rejoin'},              col = Color3.fromRGB(100,160,255)},
    }

    local list = mk('ScrollingFrame', {
        Size = UDim2.new(1, 0, 1, -62),
        Position = UDim2.new(0, 0, 0, 58),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, panel)
    mk('UIListLayout', {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, list)
    pad(6, 6, 4, 6, list)

    for i, sc in ipairs(shorts) do
        local btn = mk('TextButton', {
            Name = 'sc_' .. i,
            Size = UDim2.new(1, -8, 0, IS_MOB and 46 or 34),
            BackgroundColor3 = C.bg2,
            BorderSizePixel = 0, Text = '', AutoButtonColor = false,
        }, list)
        corner(10, btn)
        rt(btn, 'BackgroundColor3', 'bg2')

        -- Colored left indicator
        local bar = mk('Frame', {
            Size = UDim2.new(0, 3, 0.6, 0),
            Position = UDim2.new(0, 0, 0.2, 0),
            BackgroundColor3 = sc.col, BorderSizePixel = 0,
        }, btn)
        corner(3, bar)

        mk('TextLabel', {
            Name = 'label',
            Size = UDim2.new(1, -16, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = sc.label,
            Font = Enum.Font.GothamBold,
            TextSize = IS_MOB and 13 or 12,
            TextColor3 = sc.col,
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
        }, btn)

        btn.MouseEnter:Connect(function()
            tween(btn, 0.10, {BackgroundColor3 = C.bg3})
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, 0.12, {BackgroundColor3 = C.bg2})
        end)
        btn.Activated:Connect(function()
            tween(btn, 0.05, {BackgroundColor3 = sc.col})
            task.delay(0.15, function() tween(btn, 0.15, {BackgroundColor3 = C.bg2}) end)
            if exec then
                local args = {}
                for j = 2, #sc.cmd do args[j-1] = sc.cmd[j] end
                pcall(exec, sc.cmd[1], unpack(args))
            end
        end)
    end

    local function set_open(open)
        _open = open
        if open then
            panel.Visible = true
            tween(panel, 0.36,
                {Position = UDim2.new(0, 0, 0, 4)},
                Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            local t = game:GetService('TweenService'):Create(panel,
                TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
                {Position = UDim2.new(0, -(SB_W + 16), 0, 4)})
            t:Play()
        end
    end

    return {
        gui      = gui,
        set_open = set_open,
        is_open  = function() return _open end,
    }
end

return { build = build }
