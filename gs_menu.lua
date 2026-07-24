--[[
    gs_menu.lua — Main Menu (Tabs: Commands / Settings / Info)
    build(env) → returns { gui, set_open, is_open }
    env: { root, C, rt, mk, corner, stroke, pad, tween, shimmer, shadow, ts, IS_MOB,
           THEMES, theme_btns, apply_theme, active_theme,
           mode_def, get_input_mode, set_input_mode, on_mode_change,
           get_chat_prefix, set_chat_prefix,
           config, stuff, cmd_exec, cmd_input_ref }
--]]

local function build(env)
    local root          = env.root
    local C             = env.C
    local rt            = env.rt
    local mk            = env.mk
    local corner        = env.corner
    local stroke        = env.stroke
    local pad           = env.pad
    local tween         = env.tween
    local shimmer       = env.shimmer
    local shadow        = env.shadow
    local ts            = env.ts
    local IS_MOB        = env.IS_MOB
    local THEMES        = env.THEMES
    local theme_btns    = env.theme_btns
    local apply_theme   = env.apply_theme
    local active_theme  = env.active_theme  -- function() -> idx
    local mode_def      = env.mode_def
    local get_mode      = env.get_input_mode
    local set_mode      = env.set_input_mode
    local on_mode       = env.on_mode_change
    local get_pfx       = env.get_chat_prefix
    local set_pfx       = env.set_chat_prefix
    local cmd_exec      = env.cmd_exec
    local notify        = env.notify_fn

    local MENU_W = IS_MOB and 380 or 440
    local MENU_H = IS_MOB and 560 or 520
    local _open  = false

    local gui = mk('ScreenGui', {
        Name = 'goosesploit_menu', ResetOnSpawn = false,
        DisplayOrder = 997, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, root)

    local frame = mk('Frame', {
        Name = 'menu',
        Size = UDim2.new(0, MENU_W, 0, MENU_H),
        Position = UDim2.new(0.5, -MENU_W/2, 1, 30),
        BackgroundColor3 = C.bg1, BorderSizePixel = 0, Visible = false,
    }, gui)
    corner(20, frame)
    stroke(C.accent, 1.2, frame)
    shadow(frame, 24, 0.38)
    rt(frame, 'BackgroundColor3', 'bg1')
    shimmer(frame, C.accent, C.accent2)

    -- Gradient overlay on card body
    mk('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.bg2),
            ColorSequenceKeypoint.new(0.4, C.bg1),
            ColorSequenceKeypoint.new(1, C.bg1),
        }),
        Rotation = 90,
    }, frame)

    -- Header
    local hdr = mk('Frame', {
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, frame)
    corner(20, hdr)
    mk('Frame', {
        Size = UDim2.new(1, 0, 0.5, 0), Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, hdr)
    rt(hdr, 'BackgroundColor3', 'bg2')

    mk('TextLabel', {
        Size = UDim2.new(1, -56, 1, 0), Position = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1, Text = 'GooseSploit',
        Font = Enum.Font.GothamBlack, TextSize = IS_MOB and 16 or 18,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
    }, hdr)

    local x_btn = mk('TextButton', {
        Name = 'close_btn',
        Size = UDim2.new(0, IS_MOB and 32 or 28, 0, IS_MOB and 32 or 28),
        Position = UDim2.new(1, -(IS_MOB and 40 or 36), 0.5, -(IS_MOB and 16 or 14)),
        BackgroundColor3 = C.danger, BorderSizePixel = 0,
        Text = 'x', Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = Color3.fromRGB(255, 255, 255), AutoButtonColor = false,
    }, hdr)
    corner(9, x_btn)
    x_btn.MouseEnter:Connect(function() tween(x_btn, 0.1, {BackgroundColor3 = Color3.fromRGB(255, 90, 90)}) end)
    x_btn.MouseLeave:Connect(function() tween(x_btn, 0.12, {BackgroundColor3 = C.danger}) end)

    -- Tab bar
    local tab_names = {'Commands', 'Settings', 'Info'}
    local tab_btns  = {}
    local tab_pages = {}
    local active_tab = 1

    local tab_bar = mk('Frame', {
        Size = UDim2.new(1, -16, 0, 38), Position = UDim2.new(0, 8, 0, 60),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, frame)
    corner(10, tab_bar)
    pad(4, 4, 4, 4, tab_bar)
    rt(tab_bar, 'BackgroundColor3', 'bg2')

    -- Sliding active indicator
    local tab_indicator = mk('Frame', {
        Name = 'tab_indicator',
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 1,
    }, tab_bar)
    corner(6, tab_indicator)
    rt(tab_indicator, 'BackgroundColor3', 'accent')

    mk('UIListLayout', {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center,
    }, tab_bar)

    local function switch_tab(idx)
        active_tab = idx
        for i, btn in ipairs(tab_btns) do
            local on = (i == idx)
            tween(btn, 0.16, {
                BackgroundColor3 = on and C.accent or Color3.fromRGB(24, 22, 44),
                TextColor3 = on and Color3.fromRGB(255, 255, 255) or C.muted,
            })
        end
        for i, page in ipairs(tab_pages) do
            page.Visible = (i == idx)
        end
    end

    for i, name in ipairs(tab_names) do
        local tb = mk('TextButton', {
            Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = (i == 1) and C.accent or Color3.fromRGB(24, 22, 44),
            BorderSizePixel = 0, Text = name,
            Font = Enum.Font.GothamBold, TextSize = 11,
            TextColor3 = (i == 1) and Color3.fromRGB(255, 255, 255) or C.muted,
            AutoButtonColor = false, ZIndex = 2,
        }, tab_bar)
        corner(6, tb)
        pad(10, 10, 0, 0, tb)
        tab_btns[i] = tb
        tb.Activated:Connect(function() switch_tab(i) end)
    end

    local pages = mk('Frame', {
        Size = UDim2.new(1, -16, 1, -112),
        Position = UDim2.new(0, 8, 0, 104),
        BackgroundTransparency = 1, BorderSizePixel = 0,
    }, frame)

    -- PAGE 1: Commands
    local p_cmds = mk('Frame', {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = true}, pages)
    tab_pages[1] = p_cmds

    local cmd_input = mk('TextBox', {
        Name = 'quick_input',
        Size = UDim2.new(1, 0, 0, IS_MOB and 40 or 34),
        BackgroundColor3 = C.bg3, BorderSizePixel = 0,
        PlaceholderText = 'Type command + Enter...', Text = '',
        Font = Enum.Font.Gotham, TextSize = IS_MOB and 14 or 13,
        TextColor3 = C.text, PlaceholderColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
    }, p_cmds)
    corner(10, cmd_input)
    pad(12, 0, 0, 0, cmd_input)
    stroke(C.border, 1, cmd_input)
    rt(cmd_input, 'BackgroundColor3', 'bg3')

    cmd_input.Focused:Connect(function()
        local s = cmd_input:FindFirstChildOfClass('UIStroke')
        if s then tween(s, 0.14, {Color = C.accent2, Thickness = 1.5}) end
    end)
    cmd_input.FocusLost:Connect(function(enter)
        local s = cmd_input:FindFirstChildOfClass('UIStroke')
        if s then tween(s, 0.14, {Color = C.border, Thickness = 1}) end
        if enter then
            local txt = cmd_input.Text:match('^%s*(.-)%s*$')
            if txt ~= '' and cmd_exec then
                cmd_exec(txt)
                cmd_input.Text = ''
            end
        end
    end)

    local cmd_list = mk('ScrollingFrame', {
        Name = 'cmd_quick_list',
        Size = UDim2.new(1, 0, 1, -(IS_MOB and 50 or 44)),
        Position = UDim2.new(0, 0, 0, IS_MOB and 46 or 40),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, p_cmds)
    mk('UIListLayout', {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, cmd_list)

    -- PAGE 2: Settings
    local p_set = mk('Frame', {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false}, pages)
    tab_pages[2] = p_set

    local set_sf = mk('ScrollingFrame', {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, p_set)
    mk('UIListLayout', {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, set_sf)
    pad(2, 2, 4, 4, set_sf)

    local function sec(text)
        local l = mk('TextLabel', {
            Size = UDim2.new(1, -4, 0, 18), BackgroundTransparency = 1, BorderSizePixel = 0,
            Text = text, Font = Enum.Font.GothamBold, TextSize = 10,
            TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
        }, set_sf)
        rt(l, 'TextColor3', 'muted')
        return l
    end

    -- iOS toggle helper
    local function make_toggle(lbl_txt, key, initial, cb)
        local row = mk('Frame', {
            Size = UDim2.new(1, -4, 0, IS_MOB and 52 or 42),
            BackgroundColor3 = C.bg2, BorderSizePixel = 0,
        }, set_sf)
        corner(12, row)
        stroke(C.border, 1, row)
        rt(row, 'BackgroundColor3', 'bg2')

        mk('TextLabel', {
            Size = UDim2.new(1, -74, 1, 0), Position = UDim2.new(0, 14, 0, 0),
            BackgroundTransparency = 1, Text = lbl_txt,
            Font = Enum.Font.Gotham, TextSize = IS_MOB and 13 or 12,
            TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
        }, row)

        local on = (initial == nil) and true or initial
        local TW, TH = 48, IS_MOB and 26 or 22
        local track = mk('Frame', {
            Size = UDim2.new(0, TW, 0, TH),
            Position = UDim2.new(1, -(TW + 12), 0.5, -TH/2),
            BackgroundColor3 = on and C.accent or C.bg3, BorderSizePixel = 0,
        }, row)
        corner(TH, track)
        rt(track, 'BackgroundColor3', on and 'accent' or 'bg3')

        local KS = TH - 4
        local knob_on  = UDim2.new(1, -(KS + 3), 0.5, -KS/2)
        local knob_off = UDim2.new(0, 2, 0.5, -KS/2)
        local knob = mk('Frame', {
            Size = UDim2.new(0, KS, 0, KS),
            Position = on and knob_on or knob_off,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0,
        }, track)
        corner(KS, knob)

        local togbtn = mk('TextButton', {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
            Text = '', BorderSizePixel = 0,
        }, track)
        togbtn.Activated:Connect(function()
            on = not on
            tween(track, 0.2, {BackgroundColor3 = on and C.accent or C.bg3})
            tween(knob, 0.2, {Position = on and knob_on or knob_off},
                Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            if cb then pcall(cb, on) end
        end)
        return row
    end

    -- THEMES section
    sec('THEME')
    local th_grid = mk('Frame', {
        Size = UDim2.new(1, -4, 0, IS_MOB and 98 or 80),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, set_sf)
    corner(12, th_grid)
    stroke(C.border, 1, th_grid)
    rt(th_grid, 'BackgroundColor3', 'bg2')
    mk('UIListLayout', {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, th_grid)
    pad(8, 8, 8, 8, th_grid)

    for i, t in ipairs(THEMES) do
        local bw = IS_MOB and 56 or 48
        local tb = mk('TextButton', {
            Size = UDim2.new(0, bw, 1, -16),
            BackgroundColor3 = (i == active_theme()) and C.accent or C.bg3,
            BorderSizePixel = 0,
            Text = t.name,
            Font = Enum.Font.Gotham, TextSize = 9,
            TextColor3 = C.text, AutoButtonColor = false,
        }, th_grid)
        corner(10, tb)
        theme_btns[i] = tb
        local idx = i
        tb.MouseEnter:Connect(function()
            if idx ~= active_theme() then tween(tb, 0.1, {BackgroundColor3 = C.bg1}) end
        end)
        tb.MouseLeave:Connect(function()
            if idx ~= active_theme() then tween(tb, 0.1, {BackgroundColor3 = C.bg3}) end
        end)
        tb.Activated:Connect(function() apply_theme(idx) end)
    end

    -- INPUT MODE section
    sec('INPUT MODE')

    -- Track mode buttons using a plain table, keyed by id string
    local _mode_btn_map = {}  -- key=id string, value={btn, icon_lbl}

    local function refresh_mode_ui()
        local cur = get_mode()
        for id, entry in pairs(_mode_btn_map) do
            local active = (id == cur)
            tween(entry.btn, 0.15, {BackgroundColor3 = active and C.accent or C.bg3})
            if entry.icon_lbl then
                tween(entry.icon_lbl, 0.15, {TextColor3 = active and Color3.fromRGB(255,255,255) or C.muted})
            end
        end
    end

    for _, md in ipairs(mode_def) do
        local mbtn = mk('TextButton', {
            Size = UDim2.new(1, -4, 0, IS_MOB and 44 or 36),
            BackgroundColor3 = (get_mode() == md.id) and C.accent or C.bg3,
            BorderSizePixel = 0, Text = '', AutoButtonColor = false,
        }, set_sf)
        corner(10, mbtn)

        local il = mk('TextLabel', {
            Name = 'icon_lbl',
            Size = UDim2.new(0, IS_MOB and 34 or 28, 1, 0),
            BackgroundTransparency = 1, Text = md.icon or '',
            Font = Enum.Font.Gotham, TextSize = IS_MOB and 15 or 13,
            TextColor3 = (get_mode() == md.id) and Color3.fromRGB(255,255,255) or C.muted,
            BorderSizePixel = 0,
        }, mbtn)

        mk('TextLabel', {
            Size = UDim2.new(0.48, 0, 1, 0), Position = UDim2.new(0, IS_MOB and 36 or 30, 0, 0),
            BackgroundTransparency = 1, Text = md.label,
            Font = Enum.Font.GothamBold, TextSize = IS_MOB and 13 or 11,
            TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
        }, mbtn)

        mk('TextLabel', {
            Size = UDim2.new(0.38, 0, 1, 0), Position = UDim2.new(0.60, 0, 0, 0),
            BackgroundTransparency = 1, Text = md.desc,
            Font = Enum.Font.Gotham, TextSize = IS_MOB and 10 or 9,
            TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Right, BorderSizePixel = 0,
        }, mbtn)
        pad(0, 10, 0, 0, mbtn)

        local mid = md.id
        _mode_btn_map[mid] = {btn = mbtn, icon_lbl = il}

        mbtn.MouseEnter:Connect(function()
            if get_mode() ~= mid then tween(mbtn, 0.1, {BackgroundColor3 = C.bg2}) end
        end)
        mbtn.MouseLeave:Connect(function()
            if get_mode() ~= mid then tween(mbtn, 0.1, {BackgroundColor3 = C.bg3}) end
        end)
        mbtn.Activated:Connect(function()
            set_mode(mid)
            refresh_mode_ui()
            if notify then notify('mode', 'input mode: ' .. md.label, 1) end
        end)
    end

    on_mode(function() refresh_mode_ui() end)

    -- OPTIONS toggles
    sec('OPTIONS')
    make_toggle('CMD notifications',    'notifs',     true)
    make_toggle('Command history',      'cmdhistory', true)
    make_toggle('Chat prefix trigger',  'chat_pfx',  false, function(on)
        if on then set_mode('chat')
        elseif get_mode() == 'chat' then set_mode('cmdbar') end
        refresh_mode_ui()
    end)

    -- Chat prefix row
    sec('CHAT PREFIX')
    local pfx_row = mk('Frame', {
        Size = UDim2.new(1, -4, 0, IS_MOB and 50 or 40),
        BackgroundColor3 = C.bg2, BorderSizePixel = 0,
    }, set_sf)
    corner(12, pfx_row)
    stroke(C.border, 1, pfx_row)
    rt(pfx_row, 'BackgroundColor3', 'bg2')

    mk('TextLabel', {
        Size = UDim2.new(0.58, 0, 1, 0), Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1, Text = 'Chat prefix character',
        Font = Enum.Font.Gotham, TextSize = IS_MOB and 13 or 12,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
    }, pfx_row)

    local pfx_box = mk('TextBox', {
        Name = 'pfx_box',
        Size = UDim2.new(0, 56, 1, -12),
        Position = UDim2.new(1, -64, 0.5, -(IS_MOB and 19 or 14)),
        BackgroundColor3 = C.bg3, BorderSizePixel = 0,
        Text = get_pfx and get_pfx() or '.',
        Font = Enum.Font.Code, TextSize = IS_MOB and 15 or 14,
        TextColor3 = C.accent2, TextXAlignment = Enum.TextXAlignment.Center,
        ClearTextOnFocus = false,
    }, pfx_row)
    corner(8, pfx_box)
    stroke(C.border, 1, pfx_box)
    rt(pfx_box, 'BackgroundColor3', 'bg3')

    pfx_box.FocusLost:Connect(function()
        local p = pfx_box.Text:match('^%s*(.-)%s*$')
        if p ~= '' then
            if set_pfx then set_pfx(p) end
            if notify then notify('settings', 'prefix: ' .. p, 1) end
        else
            pfx_box.Text = get_pfx and get_pfx() or '.'
        end
    end)

    -- PAGE 3: Info
    local p_info = mk('Frame', {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false}, pages)
    tab_pages[3] = p_info

    local ident = pcall(function() return identifyexecutor() end) and identifyexecutor() or 'unknown'
    local lp = game:GetService('Players').LocalPlayer
    local info_lines = {
        {'Version',   'v1.0.0-gs'},
        {'Executor',  ident},
        {'Username',  lp.Name},
        {'Display',   lp.DisplayName},
        {'Game ID',   tostring(game.PlaceId)},
        {'Job ID',    game.JobId:sub(1, 18) .. '...'},
        {'Platform',  IS_MOB and 'Mobile' or 'Desktop'},
    }

    local info_sf = mk('ScrollingFrame', {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, p_info)
    mk('UIListLayout', {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, info_sf)

    for _, pair in ipairs(info_lines) do
        local row = mk('Frame', {
            Size = UDim2.new(1, -4, 0, IS_MOB and 44 or 34),
            BackgroundColor3 = C.bg2, BorderSizePixel = 0,
        }, info_sf)
        corner(10, row)
        rt(row, 'BackgroundColor3', 'bg2')

        mk('TextLabel', {
            Size = UDim2.new(0.4, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1, Text = pair[1],
            Font = Enum.Font.GothamBold, TextSize = IS_MOB and 13 or 11,
            TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
        }, row)

        mk('TextLabel', {
            Size = UDim2.new(0.58, 0, 1, 0), Position = UDim2.new(0.4, 0, 0, 0),
            BackgroundTransparency = 1, Text = pair[2],
            Font = Enum.Font.Gotham, TextSize = IS_MOB and 13 or 11,
            TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
        }, row)
    end

    -- ── open / close ──────────────────────────────────────────────────────────
    local function set_open(open)
        _open = open
        if open then
            frame.Visible = true
            frame.BackgroundTransparency = 0.3
            frame.Position = UDim2.new(0.5, -MENU_W/2, 0.5, -MENU_H/2 + 16)
            tween(frame, 0.38, {
                BackgroundTransparency = 0,
                Position = UDim2.new(0.5, -MENU_W/2, 0.5, -MENU_H/2),
            }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            tween(frame, 0.22, {BackgroundTransparency = 0.3}, Enum.EasingStyle.Sine)
            local t = ts:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
                {Position = UDim2.new(0.5, -MENU_W/2, 1, 30)})
            t:Play()
            t.Completed:Connect(function() frame.Visible = false end)
        end
    end

    x_btn.Activated:Connect(function() set_open(false) end)

    return {
        gui      = gui,
        set_open = set_open,
        is_open  = function() return _open end,
        cmd_list = cmd_list,
        cmd_input = cmd_input,
    }
end

return { build = build }
