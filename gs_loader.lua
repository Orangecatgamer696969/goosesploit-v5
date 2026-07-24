--[[
    gs_loader.lua — Interactive Pre-Install Setup Loader
    Allows customizing themes & settings inside the loader before clicking "INSTALL GOOSESPLOIT".
    build(env) → returns loader ScreenGui
--]]

local function build(env)
    local root       = env.root
    local C          = env.C
    local mk         = env.mk
    local corner     = env.corner
    local stroke     = env.stroke
    local pad        = env.pad
    local tween      = env.tween
    local shimmer    = env.shimmer
    local ts         = env.ts
    local IS_MOB     = env.IS_MOB
    local THEMES     = env.THEMES or {}
    local apply_theme = env.apply_theme or function() end
    local rt         = env.rt or function() end

    local fun_facts = {
        'Ducks have three eyelids. The third is transparent for underwater vision.',
        'Naples, Italy is the birthplace of modern pizza, circa 1800s.',
        'Octopuses have three hearts, blue blood and nine brains.',
        'A day on Venus is longer than an entire year on Venus.',
        'Sharks predate trees - they\'ve swum our oceans for 450 million years.',
        'Honey never spoils. 3,000-year-old Egyptian honey is still edible.',
        'Dolphins give each other names - unique whistle identifiers.',
        'The Moon drifts ~3.8 cm away from Earth every single year.',
        'Hot water can freeze faster than cold water - the Mpemba effect.',
        'African Grey parrots can learn 1,000+ words and use them in context.',
        'Cleopatra lived closer to the Moon landing than to the Pyramids.',
        'Plants grow faster when exposed to music, responding to vibration.',
        'A giraffe\'s tongue is ~45 cm long and dark purple.',
        'More stars exist in the universe than grains of sand on all Earth\'s beaches.',
        'A garden snail can hibernate for up to three years straight.',
        'The first video game ever made was Tennis for Two in 1958.',
        'Your brain uses about 20% of your body\'s total energy.',
        'The ocean covers 71% of Earth but only 5% has been explored.',
    }

    local loader_gui = mk('ScreenGui', {
        Name = 'goosesploit_loader', ResetOnSpawn = false,
        DisplayOrder = 9999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, root)

    local bg = mk('Frame', {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = C.bg0, BorderSizePixel = 0,
    }, loader_gui)
    rt(bg, 'BackgroundColor3', 'bg0')

    -- Animated gradient orbs (background atmosphere)
    local orb_data = {
        {Color3.fromRGB(80, 50, 200),  0.87, UDim2.new(0.2, 0, 0.15, 0), 320},
        {Color3.fromRGB(0,  90, 220),  0.90, UDim2.new(0.75, 0, 0.6, 0),  260},
        {Color3.fromRGB(120, 0, 180),  0.92, UDim2.new(0.5, 0, 0.85, 0),  200},
    }
    for i, od in ipairs(orb_data) do
        local orb = mk('Frame', {
            Size = UDim2.new(0, od[4], 0, od[4]),
            Position = UDim2.new(od[3].X.Scale, -od[4]/2, od[3].Y.Scale, -od[4]/2),
            BackgroundColor3 = od[1],
            BackgroundTransparency = od[2],
            BorderSizePixel = 0,
        }, bg)
        corner(od[4]/2, orb)
        task.spawn(function()
            local ox = od[3].X.Offset
            local oy = od[3].Y.Offset
            local d  = (i % 2 == 0) and 1 or -1
            while orb and orb.Parent do
                ts:Create(orb, TweenInfo.new(2.8 + i * 0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {Position = UDim2.new(od[3].X.Scale, ox + d*22, od[3].Y.Scale, oy + 16),
                     BackgroundTransparency = od[2] - 0.04}):Play()
                task.wait(2.8 + i * 0.4)
                ts:Create(orb, TweenInfo.new(2.8 + i * 0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {Position = UDim2.new(od[3].X.Scale, ox, od[3].Y.Scale, oy),
                     BackgroundTransparency = od[2]}):Play()
                task.wait(2.8 + i * 0.4)
            end
        end)
    end

    -- Card
    local cw = IS_MOB and 340 or 460
    local ch = IS_MOB and 400 or 420
    local card = mk('Frame', {
        Name = 'loader_card',
        Size = UDim2.new(0, cw, 0, ch),
        Position = UDim2.new(0.5, -cw/2, 0.5, -ch/2),
        BackgroundColor3 = C.bg1, BorderSizePixel = 0,
        ClipsDescendants = false,
    }, bg)
    corner(22, card)
    rt(card, 'BackgroundColor3', 'bg1')
    shimmer(card, C.accent, C.accent2)

    -- NEON GLOW BORDER
    local neon_halo = mk('ImageLabel', {
        Name = 'neon_halo',
        Size = UDim2.new(1, 48, 1, 48),
        Position = UDim2.new(0, -24, 0, -24),
        BackgroundTransparency = 1,
        Image = 'rbxassetid://5028857084',
        ImageColor3 = C.accent,
        ImageTransparency = 0.55,
        ScaleType = Enum.ScaleType.Stretch,
        ZIndex = card.ZIndex - 1,
    }, card)

    local neon_stroke = mk('UIStroke', {
        Color = C.accent,
        Thickness = IS_MOB and 2.5 or 2,
        Transparency = 0,
    }, card)

    local function neon_side_line(x_pos, anchor_x)
        local line = mk('Frame', {
            Name = 'neon_side',
            Size = UDim2.new(0, 3, 0.6, 0),
            Position = UDim2.new(x_pos, 0, 0.2, 0),
            AnchorPoint = Vector2.new(anchor_x, 0),
            BackgroundColor3 = C.accent2,
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
        }, card)
        corner(3, line)
        return line
    end
    local neon_left  = neon_side_line(0, 1)
    local neon_right = neon_side_line(1, 0)

    task.spawn(function()
        local phase = 0
        while card and card.Parent do
            phase = (phase + 1) % 2
            local target_color   = (phase == 0) and C.accent2 or C.accent
            local target_color2  = (phase == 0) and C.accent  or C.accent2
            local target_alpha   = (phase == 0) and 0.45 or 0.60

            ts:Create(neon_stroke, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                {Color = target_color, Thickness = (phase == 0) and (IS_MOB and 3 or 2.5) or (IS_MOB and 2.5 or 2)}):Play()

            ts:Create(neon_halo, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                {ImageColor3 = target_color, ImageTransparency = target_alpha}):Play()

            if neon_left and neon_left.Parent then
                ts:Create(neon_left, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {BackgroundColor3 = target_color2, BackgroundTransparency = (phase == 0) and 0.1 or 0.4,
                     Size = UDim2.new(0, 3, (phase == 0) and 0.7 or 0.5, 0)}):Play()
            end
            if neon_right and neon_right.Parent then
                ts:Create(neon_right, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {BackgroundColor3 = target_color, BackgroundTransparency = (phase == 0) and 0.4 or 0.1,
                     Size = UDim2.new(0, 3, (phase == 0) and 0.5 or 0.7, 0)}):Play()
            end

            task.wait(1.8)
        end
    end)

    -- Header
    mk('TextLabel', {
        Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 12),
        BackgroundTransparency = 1,
        Text = 'GOOSESPLOIT',
        Font = Enum.Font.GothamBlack,
        TextSize = IS_MOB and 24 or 28,
        TextColor3 = C.text, BorderSizePixel = 0,
    }, card)

    local sub_lbl = mk('TextLabel', {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, 48),
        BackgroundTransparency = 1,
        Text = 'v1.0.0-gs  ·  Setup & Configuration',
        Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = C.muted, BorderSizePixel = 0,
    }, card)

    -- ═════════════════════════════════════════════════════════════════════════
    -- CONFIGURATION CONTAINER (Phase 1)
    -- ═════════════════════════════════════════════════════════════════════════
    local config_frame = mk('Frame', {
        Name = 'config_frame',
        Size = UDim2.new(1, -32, 1, -120),
        Position = UDim2.new(0, 16, 0, 70),
        BackgroundTransparency = 1, BorderSizePixel = 0,
    }, card)

    mk('UIListLayout', {
        Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
    }, config_frame)

    -- Theme section title
    mk('TextLabel', {
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1, Text = 'SELECT THEME',
        Font = Enum.Font.GothamBold, TextSize = 10,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
    }, config_frame)

    -- Theme Grid (2 rows x 4 cols)
    local theme_container = mk('Frame', {
        Size = UDim2.new(1, 0, 0, IS_MOB and 88 or 74),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, config_frame)
    corner(10, theme_container)
    stroke(C.border, 1, theme_container)
    rt(theme_container, 'BackgroundColor3', 'bg2')
    pad(6, 6, 6, 6, theme_container)

    local theme_grid = mk('UIGridLayout', {
        CellSize = UDim2.new(0.23, 0, 0.44, 0),
        CellPadding = UDim2.new(0.02, 0, 0.08, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, theme_container)

    local theme_buttons = {}
    for i, t in ipairs(THEMES) do
        local tb = mk('TextButton', {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = (i == 6) and C.accent or C.bg3,
            BorderSizePixel = 0,
            Text = t.name,
            Font = Enum.Font.GothamBold, TextSize = 8,
            TextColor3 = C.text, AutoButtonColor = false,
        }, theme_container)
        corner(6, tb)
        theme_buttons[i] = tb

        local idx = i
        tb.Activated:Connect(function()
            apply_theme(idx)
            for j, btn in ipairs(theme_buttons) do
                tween(btn, 0.15, {BackgroundColor3 = (j == idx) and C.accent or C.bg3})
            end
        end)
    end

    -- Options section title
    mk('TextLabel', {
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1, Text = 'SETTINGS & PREFERENCES',
        Font = Enum.Font.GothamBold, TextSize = 10,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
    }, config_frame)

    -- Options row (Chat Prefix + Toggles)
    local opt_row = mk('Frame', {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, config_frame)
    corner(10, opt_row)
    stroke(C.border, 1, opt_row)
    rt(opt_row, 'BackgroundColor3', 'bg2')

    mk('TextLabel', {
        Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = 'Chat Prefix Character',
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, opt_row)

    local pfx_box = mk('TextBox', {
        Size = UDim2.new(0, 44, 0, 26),
        Position = UDim2.new(1, -52, 0.5, -13),
        BackgroundColor3 = C.bg3, BorderSizePixel = 0,
        Text = '.', Font = Enum.Font.Code, TextSize = 14,
        TextColor3 = C.accent2, TextXAlignment = Enum.TextXAlignment.Center,
    }, opt_row)
    corner(6, pfx_box)
    stroke(C.border, 1, pfx_box)

    -- INSTALL BUTTON
    local install_btn = mk('TextButton', {
        Name = 'install_btn',
        Size = UDim2.new(1, 0, 0, 46),
        Position = UDim2.new(0, 0, 1, -46),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
        Text = 'INSTALL GOOSESPLOIT',
        Font = Enum.Font.GothamBlack,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        AutoButtonColor = false,
    }, config_frame)
    corner(12, install_btn)
    shimmer(install_btn, C.accent, C.accent2)

    install_btn.MouseEnter:Connect(function()
        tween(install_btn, 0.15, {BackgroundColor3 = C.accent2})
    end)
    install_btn.MouseLeave:Connect(function()
        tween(install_btn, 0.15, {BackgroundColor3 = C.accent})
    end)

    -- ═════════════════════════════════════════════════════════════════════════
    -- INSTALLATION PROGRESS CONTAINER (Phase 2)
    -- ═════════════════════════════════════════════════════════════════════════
    local install_frame = mk('Frame', {
        Name = 'install_frame',
        Size = UDim2.new(1, -32, 1, -120),
        Position = UDim2.new(0, 16, 0, 80),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Visible = false,
    }, card)

    -- Progress track
    local track = mk('Frame', {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0, 10),
        BackgroundColor3 = C.bg3, BorderSizePixel = 0,
    }, install_frame)
    corner(3, track)

    local fill = mk('Frame', {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.accent, BorderSizePixel = 0,
    }, track)
    corner(3, fill)

    -- Fact card
    local fact_bg = mk('Frame', {
        Size = UDim2.new(1, 0, 0, 100),
        Position = UDim2.new(0, 0, 0, 32),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, install_frame)
    corner(12, fact_bg)
    stroke(C.border, 1, fact_bg)

    mk('TextLabel', {
        Size = UDim2.new(1, -16, 0, 16),
        Position = UDim2.new(0, 12, 0, 8),
        BackgroundTransparency = 1, Text = 'Did you know',
        Font = Enum.Font.GothamBold, TextSize = 10,
        TextColor3 = C.accent2, TextXAlignment = Enum.TextXAlignment.Left,
    }, fact_bg)

    local fact_lbl = mk('TextLabel', {
        Size = UDim2.new(1, -24, 1, -30),
        Position = UDim2.new(0, 12, 0, 26),
        BackgroundTransparency = 1,
        Text = fun_facts[math.random(#fun_facts)],
        Font = Enum.Font.Gotham, TextSize = 12,
        TextColor3 = C.text, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, fact_bg)

    local step_lbl = mk('TextLabel', {
        Size = UDim2.new(1, -50, 0, 16),
        Position = UDim2.new(0, 0, 0, 145),
        BackgroundTransparency = 1, Text = 'Initializing...',
        Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
    }, install_frame)

    local pct_lbl = mk('TextLabel', {
        Size = UDim2.new(0, 44, 0, 16),
        Position = UDim2.new(1, -44, 0, 145),
        BackgroundTransparency = 1, Text = '0%',
        Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = C.accent, TextXAlignment = Enum.TextXAlignment.Right,
    }, install_frame)

    -- Animate card entrance
    card.Position = UDim2.new(0.5, -cw/2, 0.5, -ch/2 + 20)
    card.BackgroundTransparency = 0.4
    tween(card, 0.45, {
        Position = UDim2.new(0.5, -cw/2, 0.5, -ch/2),
        BackgroundTransparency = 0,
    }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    -- INSTALL BUTTON CLICK HANDLER
    install_btn.Activated:Connect(function()
        config_frame.Visible = false
        install_frame.Visible = true
        sub_lbl.Text = 'v1.0.0-gs  ·  Installing...'

        task.spawn(function()
            local steps = {
                {t = 'Loading commands...',          p = 0.14},
                {t = 'Parsing player selectors...', p = 0.30},
                {t = 'Registering hooks...',         p = 0.46},
                {t = 'Building UI components...',    p = 0.62},
                {t = 'Applying config...',           p = 0.78},
                {t = 'Connecting listeners...',      p = 0.91},
                {t = 'Ready.',                       p = 1.00},
            }
            for _, s in ipairs(steps) do
                task.wait(0.28)
                pcall(function()
                    step_lbl.Text = s.t
                    pct_lbl.Text  = math.floor(s.p * 100) .. '%'
                    fact_lbl.Text = fun_facts[math.random(#fun_facts)]
                    tween(fill, 0.3, {Size = UDim2.new(s.p, 0, 1, 0)})
                end)
            end
            task.wait(0.4)

            -- Notify parent main.lua / Gooseadmin that installation is complete!
            if env.on_install then
                pcall(env.on_install, {
                    prefix = pfx_box.Text
                })
            end

            -- Fade out and destroy loader GUI
            tween(card, 0.35, {
                Position = UDim2.new(0.5, -cw/2, 0.5, -ch/2 - 20),
                BackgroundTransparency = 1,
            }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
            tween(bg, 0.35, {BackgroundTransparency = 1})

            task.wait(0.4)
            pcall(function() loader_gui:Destroy() end)
        end)
    end)

    return loader_gui
end

return { build = build }
