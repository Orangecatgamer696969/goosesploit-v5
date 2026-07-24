--[[
    gs_themes.lua — GooseSploit Theme System
    Usage:  local themes = require('gs_themes')  -- or loadstring(readfile(...))()
    Call:   local T = themes.build(config_get_fn)
    T exposes: T.C, T.THEMES, T.rt, T.apply, T.btns, T.active_idx, T.create_custom, T.neon_pulse_color
--]]

local function create_custom(accent_color)
    local h, s, v = accent_color:ToHSV()
    return {
        name = 'Custom', icon = '',
        bg0 = Color3.fromHSV(h, math.min(s, 0.2), 0.03),
        bg1 = Color3.fromHSV(h, math.min(s, 0.2), 0.06),
        bg2 = Color3.fromHSV(h, math.min(s, 0.2), 0.10),
        bg3 = Color3.fromHSV(h, math.min(s, 0.2), 0.14),
        accent = accent_color,
        accent2 = Color3.fromHSV((h + 0.1) % 1, s, math.min(v + 0.2, 1)),
        glow = Color3.fromHSV(h, s, math.min(v + 0.1, 1)),
        success = Color3.fromRGB(50, 210, 120),
        danger = Color3.fromRGB(240, 65, 65),
        warn = Color3.fromRGB(255, 185, 45),
        text = Color3.fromHSV(h, 0.05, 0.95),
        muted = Color3.fromHSV(h, math.min(s, 0.3), 0.5),
        border = Color3.fromHSV(h, math.min(s, 0.2), 0.22),
    }
end

local function neon_pulse_color(base_color, t)
    local h, s, v = base_color:ToHSV()
    local wave = (math.sin(t * math.pi * 2) + 1) / 2
    return Color3.fromHSV(h, s * (1 - wave * 0.2), math.clamp(v + wave * 0.4, 0, 1))
end

local function build(cfg_get, cfg_set)

    local THEMES = {
        {
            name='Midnight',  icon='',
            bg0=Color3.fromRGB(8,8,14),    bg1=Color3.fromRGB(14,14,22),
            bg2=Color3.fromRGB(20,20,32),  bg3=Color3.fromRGB(28,28,44),
            accent=Color3.fromRGB(130,100,255),  accent2=Color3.fromRGB(80,190,255),
            glow=Color3.fromRGB(110,80,220),
            success=Color3.fromRGB(50,210,120), danger=Color3.fromRGB(240,65,65), warn=Color3.fromRGB(255,185,45),
            text=Color3.fromRGB(238,235,255), muted=Color3.fromRGB(105,95,148), border=Color3.fromRGB(46,42,74),
        },
        {
            name='Ocean',  icon='',
            bg0=Color3.fromRGB(6,10,18),   bg1=Color3.fromRGB(10,16,28),
            bg2=Color3.fromRGB(14,22,40),  bg3=Color3.fromRGB(18,30,56),
            accent=Color3.fromRGB(0,155,255),  accent2=Color3.fromRGB(0,225,200),
            glow=Color3.fromRGB(0,120,210),
            success=Color3.fromRGB(50,210,120), danger=Color3.fromRGB(240,65,65), warn=Color3.fromRGB(255,185,45),
            text=Color3.fromRGB(215,238,255), muted=Color3.fromRGB(72,126,175), border=Color3.fromRGB(24,56,96),
        },
        {
            name='Forest',  icon='',
            bg0=Color3.fromRGB(6,12,8),    bg1=Color3.fromRGB(10,18,12),
            bg2=Color3.fromRGB(14,26,16),  bg3=Color3.fromRGB(18,36,20),
            accent=Color3.fromRGB(45,195,75),  accent2=Color3.fromRGB(110,240,90),
            glow=Color3.fromRGB(30,160,55),
            success=Color3.fromRGB(50,210,120), danger=Color3.fromRGB(240,65,65), warn=Color3.fromRGB(255,185,45),
            text=Color3.fromRGB(210,238,205), muted=Color3.fromRGB(72,135,85), border=Color3.fromRGB(26,76,34),
        },
        {
            name='Crimson',  icon='',
            bg0=Color3.fromRGB(14,6,6),    bg1=Color3.fromRGB(22,10,10),
            bg2=Color3.fromRGB(32,14,14),  bg3=Color3.fromRGB(44,18,18),
            accent=Color3.fromRGB(255,55,55),  accent2=Color3.fromRGB(255,155,55),
            glow=Color3.fromRGB(200,40,40),
            success=Color3.fromRGB(50,210,120), danger=Color3.fromRGB(240,65,65), warn=Color3.fromRGB(255,185,45),
            text=Color3.fromRGB(255,230,230), muted=Color3.fromRGB(158,85,85), border=Color3.fromRGB(76,26,26),
        },
        {
            name='Mono',  icon='',
            bg0=Color3.fromRGB(8,8,8),     bg1=Color3.fromRGB(14,14,14),
            bg2=Color3.fromRGB(20,20,20),  bg3=Color3.fromRGB(30,30,30),
            accent=Color3.fromRGB(195,195,195),  accent2=Color3.fromRGB(255,255,255),
            glow=Color3.fromRGB(160,160,160),
            success=Color3.fromRGB(140,215,140), danger=Color3.fromRGB(215,80,80), warn=Color3.fromRGB(215,175,75),
            text=Color3.fromRGB(240,240,240), muted=Color3.fromRGB(115,115,115), border=Color3.fromRGB(48,48,48),
        },
        {
            name='Neon Purple',  icon='',
            bg0=Color3.fromRGB(5,0,10),    bg1=Color3.fromRGB(10,0,18),
            bg2=Color3.fromRGB(16,0,28),   bg3=Color3.fromRGB(24,0,40),
            accent=Color3.fromRGB(180,0,255),  accent2=Color3.fromRGB(220,100,255),
            glow=Color3.fromRGB(160,0,240),
            success=Color3.fromRGB(50,210,120), danger=Color3.fromRGB(240,65,65), warn=Color3.fromRGB(255,185,45),
            text=Color3.fromRGB(245,230,255), muted=Color3.fromRGB(120,60,160), border=Color3.fromRGB(45,0,70),
        },
        {
            name='Neon Cyan',  icon='',
            bg0=Color3.fromRGB(0,8,10),    bg1=Color3.fromRGB(0,14,18),
            bg2=Color3.fromRGB(0,22,28),   bg3=Color3.fromRGB(0,34,40),
            accent=Color3.fromRGB(0,255,255),  accent2=Color3.fromRGB(0,180,255),
            glow=Color3.fromRGB(0,200,255),
            success=Color3.fromRGB(50,210,120), danger=Color3.fromRGB(240,65,65), warn=Color3.fromRGB(255,185,45),
            text=Color3.fromRGB(220,255,255), muted=Color3.fromRGB(60,140,160), border=Color3.fromRGB(0,55,70),
        },
        {
            name='Neon Rose',  icon='',
            bg0=Color3.fromRGB(10,0,5),    bg1=Color3.fromRGB(18,0,10),
            bg2=Color3.fromRGB(28,0,16),   bg3=Color3.fromRGB(40,0,24),
            accent=Color3.fromRGB(255,0,128),  accent2=Color3.fromRGB(255,100,180),
            glow=Color3.fromRGB(240,0,140),
            success=Color3.fromRGB(50,210,120), danger=Color3.fromRGB(240,65,65), warn=Color3.fromRGB(255,185,45),
            text=Color3.fromRGB(255,230,240), muted=Color3.fromRGB(160,60,100), border=Color3.fromRGB(70,0,35),
        },
    }

    -- Live colour table – updated in-place so all closures always read current values
    local C = {}
    for k, v in pairs(THEMES[1]) do
        if k ~= 'name' and k ~= 'icon' then C[k] = v end
    end

    -- Registry of objects that need re-colouring on theme change: {o, p, k}
    local _themed = {}
    local _theme_btns = {}
    local _active = 1

    local ts = game:GetService('TweenService')
    local function tw(obj, dur, props)
        if obj and obj.Parent then
            ts:Create(obj, TweenInfo.new(dur, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
        end
    end

    local function rt(obj, prop, key)
        if obj then table.insert(_themed, {o=obj, p=prop, k=key}) end
    end

    local function apply(idx)
        _active = idx
        local T = THEMES[idx]
        for k, v in pairs(T) do
            if k ~= 'name' and k ~= 'icon' then C[k] = v end
        end
        for _, e in ipairs(_themed) do
            pcall(function()
                if e.o and e.o.Parent then tw(e.o, 0.22, {[e.p] = C[e.k]}) end
            end)
        end
        for i, tb in ipairs(_theme_btns) do
            pcall(function() tw(tb, 0.15, {BackgroundColor3 = (i == idx) and C.accent or C.bg3}) end)
        end
        if cfg_set then pcall(cfg_set, 'ui_theme', idx) end
    end

    return {
        THEMES           = THEMES,
        C                = C,
        rt               = rt,
        apply            = apply,
        btns             = _theme_btns,
        active           = function() return _active end,
        create_custom    = create_custom,
        neon_pulse_color = neon_pulse_color,
    }
end

return {
    build = build,
    create_custom = create_custom,
    neon_pulse_color = neon_pulse_color
}
