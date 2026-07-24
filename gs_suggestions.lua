--[[
    GooseSploit v4 — Suggestions
    Auto-complete suggestion dropdown for commands.
]]

local function build(env)
    local mk, rt = env.mk, env.rt
    local C = env.C
    
    local w = env.CB_W or 340
    
    local gui = mk("ScreenGui", {
        Name = "GSSuggestions",
        ResetOnSpawn = false,
        DisplayOrder = 1001,
        Parent = env.root
    })
    
    local frame = mk("Frame", {
        Size = UDim2.new(0, w, 0, 0),
        Position = env.IS_MOB and UDim2.new(0.5, -w/2, 1, -120) or UDim2.new(0.5, -w/2, 0, 54),
        BackgroundColor3 = C.bg1,
        AutomaticSize = Enum.AutomaticSize.Y,
        Visible = false,
        Parent = gui
    })
    rt(frame, "BackgroundColor3", "bg1")
    env.corner(frame, 10)
    env.stroke(frame, "accent", 1)
    env.shadow(frame)
    
    local layout = mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
        Parent = frame
    })
    
    local padding = mk("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 4),
        Parent = frame
    })
    
    local suggestion_buttons = {}
    
    local function clear()
        pcall(function()
            frame.Visible = false
            for _, btn in ipairs(suggestion_buttons) do
                btn:Destroy()
            end
            table.clear(suggestion_buttons)
        end)
    end
    
    local function show(query, command_map)
        pcall(function()
            clear()
            if not query or query == "" then return end
            
            local matches = {}
            local q_lower = query:lower()
            for cmd_name, _ in pairs(command_map) do
                if string.sub(cmd_name:lower(), 1, #q_lower) == q_lower then
                    table.insert(matches, cmd_name)
                end
            end
            
            table.sort(matches)
            
            local count = 0
            for _, match_name in ipairs(matches) do
                if count >= 7 then break end
                count = count + 1
                
                local btn = mk("TextButton", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundColor3 = C.bg2,
                    Text = "  " .. match_name,
                    Font = Enum.Font.Gotham,
                    TextSize = 14,
                    TextColor3 = C.text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutoButtonColor = false,
                    Parent = frame
                })
                rt(btn, "TextColor3", "text")
                env.corner(btn, 8)
                
                btn.MouseEnter:Connect(function()
                    env.tween(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.accent})
                end)
                btn.MouseLeave:Connect(function()
                    env.tween(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.bg2})
                end)
                
                btn.MouseButton1Click:Connect(function()
                    clear()
                    if env.on_select then
                        pcall(env.on_select, match_name)
                    end
                end)
                
                table.insert(suggestion_buttons, btn)
            end
            
            if count > 0 then
                frame.Visible = true
            end
        end)
    end
    
    return { gui = gui, show = show, clear = clear, frame = frame }
end

return { build = build }
