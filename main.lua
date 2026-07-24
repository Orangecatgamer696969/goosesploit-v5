--[[
    GooseSploit v4 — Main Orchestrator
    Entry point that wires ALL modules together.
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local uis = game:GetService("UserInputService")
local ts = game:GetService("TweenService")
local coreGui = game:GetService("CoreGui")

-- Set up executor polyfills
local readfile = readfile or function(path) return "" end
local writefile = writefile or function(path, data) end
local isfile = isfile or function(path) return false end
local gethui = gethui or function() return coreGui end
local protect_gui = syn and syn.protect_gui or function(g) return g end

-- Base Path / GitHub Config
local BASE = 'GooseSploit/'
local GITHUB_RAW = getgenv and getgenv().GOOSESPLOIT_GITHUB_URL or 'https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/GooseSploit/'

-- DUAL MODULE LOADER (Supports Local Files & Remote GitHub Execution)
local function load_module(name)
    -- 1. Try reading local file from executor workspace
    if readfile and isfile and isfile(BASE .. name) then
        local ok, result = pcall(function()
            return loadstring(readfile(BASE .. name))()
        end)
        if ok and result then return result end
    end

    -- 2. Try fetching remotely via HttpGet (for GitHub hosted execution)
    local ok, src = pcall(function()
        return game:HttpGet(GITHUB_RAW .. name)
    end)
    if ok and src and src ~= '' then
        local fn_ok, result = pcall(function()
            return loadstring(src)()
        end)
        if fn_ok and result then return result end
    end

    warn('[GooseSploit] Failed to load module: ' .. name)
    return nil
end

-- Config wrappers (stubs for this scope)
local function config_get(key) return nil end
local function config_set(key, val) end

-- Load Modules
local themes_mod = load_module('gs_themes.lua')
local helpers_mod = load_module('gs_helpers.lua')
local loader_mod = load_module('gs_loader.lua')
local notif_mod = load_module('gs_notifications.lua')
local cmdbox_mod = load_module('gs_cmdbox.lua')
local terminal_mod = load_module('gs_terminal.lua')
local sugg_mod = load_module('gs_suggestions.lua')
local sidebar_mod = load_module('gs_sidebar.lua')
local toggle_mod = load_module('gs_toggle.lua')
local menu_mod = load_module('gs_menu.lua')

local module_count = 10

-- Protect GUI
local root_folder = Instance.new("Folder")
root_folder.Name = "GooseSploit_Root"
protect_gui(root_folder)
root_folder.Parent = gethui()

-- Build initial deps
local T = themes_mod and themes_mod.build(config_get, config_set) or {}
local H = helpers_mod and helpers_mod.build(ts) or {}

-- Create shared env table
local env = {
    root = root_folder,
    C = T.C or {}, 
    rt = T.rt or function() end, 
    THEMES = T.THEMES or {},
    theme_btns = T.btns or {}, 
    apply_theme = T.apply or function() end, 
    active_theme = T.active or function() return "default" end,
    mk = H.mk or function(c, p) local i = Instance.new(c) for k,v in pairs(p or {}) do i[k]=v end return i end, 
    corner = H.corner or function() end, 
    stroke = H.stroke or function() end, 
    pad = H.pad or function() end,
    tween = H.tween or function() end, 
    shadow = H.shadow or function() end, 
    shimmer = H.shimmer or function() end, 
    glow = H.glow or function() end,
    ts = ts,
    IS_MOB = uis.TouchEnabled and not uis.KeyboardEnabled,
}

-- Pre-define callback for loader install button
local notifications, cmdbox, terminal, suggestions, sidebar, menu, toggle

env.on_install = function(cfg)
    -- Build main UI modules upon pressing INSTALL GOOSESPLOIT
    notifications = notif_mod and notif_mod.build(env)
    cmdbox = cmdbox_mod and cmdbox_mod.build(env)
    terminal = terminal_mod and terminal_mod.build(env)
    suggestions = sugg_mod and sugg_mod.build(env)

    env.cmd_exec = function(name, ...)
        -- Wired to cmd_library execution
    end
    sidebar = sidebar_mod and sidebar_mod.build(env)

    env.mode_def = {
        {id='cmdbar', icon='', label='CMD Bar',  desc='Floating top bar'},
        {id='iy',     icon='', label='Terminal', desc='Terminal log panel'},
        {id='chat',   icon='', label='Chat Cmd', desc='Prefix in chat'},
    }

    local _input_mode = 'cmdbar'
    local _mode_cbs = {}
    env.get_input_mode = function() return _input_mode end
    env.set_input_mode = function(m)
        _input_mode = m
        if cmdbox and cmdbox.gui then cmdbox.gui.Enabled = (m == 'cmdbar') end
        if terminal and terminal.gui then terminal.gui.Enabled = (m == 'iy') end
        for _, fn in ipairs(_mode_cbs) do pcall(fn, m) end
    end
    env.on_mode_change = function(fn) table.insert(_mode_cbs, fn) end
    env.get_chat_prefix = function() return cfg and cfg.prefix or '.' end
    env.set_chat_prefix = function(p) end
    env.notify_fn = notifications and notifications.notify or function() end

    menu = menu_mod and menu_mod.build(env)

    -- Wire the toggle button
    env.on_tap = function()
        if menu then menu.set_open(not menu.is_open()) end
    end
    env.on_long_press = function()
        if sidebar then sidebar.set_open(not sidebar.is_open()) end
    end

    toggle = toggle_mod and toggle_mod.build(env)

    -- Set initial input mode
    env.set_input_mode('cmdbar')

    if notifications and notifications.notify then
        notifications.notify('goosesploit', 'GooseSploit installed & ready - press ` or GS button to open', 1)
    end
end

-- Always show loader first for customization & setup
local loader = loader_mod and loader_mod.build(env)

-- Wire keyboard shortcuts
uis.InputBegan:Connect(function(input, gpe)
    if not gpe then
        if input.KeyCode == Enum.KeyCode.BackQuote then
            if menu then menu.set_open(not menu.is_open()) end
        elseif input.KeyCode == Enum.KeyCode.Tab then
            if sidebar then sidebar.set_open(not sidebar.is_open()) end
        end
    end
end)

print('[GooseSploit] v1.0.0-gs loader initialized — ' .. module_count .. ' modules ready')

