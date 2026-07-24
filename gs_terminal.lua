--[[
    GooseSploit v4 — Terminal
    IY-style terminal panel with log and input.
]]

local function build(env)
    local mk, rt = env.mk, env.rt
    local C = env.C
    
    local w = env.IS_MOB and 360 or 420
    local h = env.IS_MOB and 280 or 320
    
    local gui = mk("ScreenGui", {
        Name = "GSTerminal",
        ResetOnSpawn = false,
        DisplayOrder = 998,
        Enabled = false,
        Parent = env.root
    })
    
    local main = mk("Frame", {
        Name = "Main",
        Size = UDim2.new(0, w, 0, h),
        Position = env.IS_MOB and UDim2.new(0.5, -w/2, 1, -h - 14) or UDim2.new(1, -w - 14, 1, -h - 14),
        BackgroundColor3 = C.bg1,
        Parent = gui
    })
    rt(main, "BackgroundColor3", "bg1")
    env.corner(14, main)
    env.stroke(C.accent, 1, main)
    env.shadow(main, 16, 0.4)
    
    -- Shimmer top line
    local shimmer_line = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Parent = main
    })
    env.corner(2, shimmer_line)
    mk('UIGradient', {Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.accent),
        ColorSequenceKeypoint.new(0.5, C.accent2),
        ColorSequenceKeypoint.new(1, C.accent),
    })}, shimmer_line)
    
    -- Header
    local header = mk("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 2),
        BackgroundColor3 = C.bg2,
        BorderSizePixel = 0,
        Parent = main
    })
    rt(header, "BackgroundColor3", "bg2")
    env.corner(14, header)
    -- hide bottom corners of header
    local header_bottom = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 1, -14),
        BackgroundColor3 = C.bg2,
        BorderSizePixel = 0,
        Parent = header
    })
    rt(header_bottom, "BackgroundColor3", "bg2")
    
    local title = mk("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = "GooseSploit Terminal",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = header
    })
    rt(title, "TextColor3", "text")
    
    -- Dots
    local dots = mk("Frame", {
        Size = UDim2.new(0, 40, 1, 0),
        Position = UDim2.new(1, -40, 0, 0),
        BackgroundTransparency = 1,
        Parent = header
    })
    local dot_colors = {Color3.fromRGB(255, 95, 86), Color3.fromRGB(255, 189, 46), Color3.fromRGB(39, 201, 63)}
    for i, col in ipairs(dot_colors) do
        local dot = mk("Frame", {
            Size = UDim2.new(0, 8, 0, 8),
            Position = UDim2.new(0, (i-1)*12 + 4, 0.5, -4),
            BackgroundColor3 = col,
            Parent = dots
        })
        env.corner(4, dot)
    end
    
    -- Log Output
    local log_container = mk("ScrollingFrame", {
        Size = UDim2.new(1, -8, 1, -30 - 40 - 4),
        Position = UDim2.new(0, 4, 0, 32),
        BackgroundTransparency = 1,
        ScrollBarThickness = 4,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = main
    })
    
    local log_layout = mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 1),
        Parent = log_container
    })
    
    local log_lines = {}
    local layout_order = 0
    
    local function iy_log(text, color)
        local ok, err = pcall(function()
            layout_order = layout_order + 1
            local line = mk("TextLabel", {
                Size = UDim2.new(1, -4, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = text,
                RichText = true,
                Font = Enum.Font.Code,
                TextSize = env.IS_MOB and 12 or 11,
                TextColor3 = color or C.text,
                TextTransparency = 1,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = layout_order,
                Parent = log_container
            })
            if not color then rt(line, "TextColor3", "text") end
            
            env.tween(line, 0.3, {TextTransparency = 0})
            
            table.insert(log_lines, line)
            if #log_lines > 200 then
                local old = table.remove(log_lines, 1)
                old:Destroy()
            end
            
            task.defer(function()
                log_container.CanvasPosition = Vector2.new(0, log_layout.AbsoluteContentSize.Y)
            end)
        end)
    end
    
    -- Input Row
    local input_row = mk("Frame", {
        Size = UDim2.new(1, -16, 0, 30),
        Position = UDim2.new(0, 8, 1, -38),
        BackgroundColor3 = C.bg3,
        Parent = main
    })
    rt(input_row, "BackgroundColor3", "bg3")
    env.corner(8, input_row)
    env.stroke(C.border, 1, input_row)
    
    local prompt = mk("TextLabel", {
        Size = UDim2.new(0, 20, 1, 0),
        BackgroundTransparency = 1,
        Text = ">",
        Font = Enum.Font.Code,
        TextSize = 14,
        TextColor3 = C.accent,
        Parent = input_row
    })
    rt(prompt, "TextColor3", "accent")
    
    local input = mk("TextBox", {
        Size = UDim2.new(1, -24, 1, 0),
        Position = UDim2.new(0, 20, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = "command args...",
        Text = "",
        Font = Enum.Font.Code,
        TextSize = 12,
        TextColor3 = C.text,
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = input_row
    })
    rt(input, "TextColor3", "text")
    
    input.Focused:Connect(function()
        env.tween(input_row, 0.2, {BackgroundColor3 = C.bg2})
        local s = input_row:FindFirstChildOfClass('UIStroke')
        if s then env.tween(s, 0.2, {Color = C.accent2}) end
    end)
    
    input.FocusLost:Connect(function(enter)
        env.tween(input_row, 0.2, {BackgroundColor3 = C.bg3})
        local s = input_row:FindFirstChildOfClass('UIStroke')
        if s then env.tween(s, 0.2, {Color = C.border}) end
        if enter and input.Text ~= "" then
            local cmd = input.Text
            input.Text = ""
            iy_log("> " .. cmd, C.muted)
            if env.on_submit then
                pcall(env.on_submit, cmd)
            end
        end
    end)
    
    task.delay(3.5, function()
        iy_log("GooseSploit v1.0.0-gs - type commands below", C.accent)
    end)
    
    return { gui = gui, iy_log = iy_log, input = input }
end

return { build = build }
