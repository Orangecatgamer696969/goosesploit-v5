--[[
    GooseSploit v4 — Notifications
    Toast notification system.
]]

local function build(env)
    local mk = env.mk
    local rt = env.rt
    local C = env.C
    local IS_MOB = env.IS_MOB

    local gui = mk("ScreenGui", {
        Name = "GS_Notifications",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = env.root
    })

    local width = IS_MOB and 340 or 360
    local height = IS_MOB and 46 or 38
    
    local container = mk("Frame", {
        Name = "Container",
        Size = UDim2.new(0, width, 1, -20),
        Position = UDim2.new(1, -width - 20, 0, 10),
        BackgroundTransparency = 1,
        Parent = gui
    })

    local listLayout = mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
        Parent = container
    })

    local template = mk("Frame", {
        Name = "Template",
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = C.bg1,
        BackgroundTransparency = 1,
        Visible = false,
        Parent = container
    })
    env.corner(12, template)
    
    env.stroke(C.border, 1, template)

    local accentBar = mk("Frame", {
        Name = "AccentBar",
        Size = UDim2.new(0, 3, 0.7, 0),
        Position = UDim2.new(0, 8, 0.15, 0),
        BackgroundColor3 = C.accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = template
    })
    env.corner(2, accentBar)
    rt(accentBar, "BackgroundColor3", "accent")

    local label = mk("TextLabel", {
        Name = "label",
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 20, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = IS_MOB and 15 or 14,
        TextColor3 = C.text,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        RichText = true,
        Parent = template
    })
    rt(label, "TextColor3", "text")

    local active_notifications = {}
    local layoutOrder = 0

    local function notify(log, text, log_type)
        local notif = template:Clone()
        notif.Visible = true
        notif.Parent = container
        layoutOrder = layoutOrder + 1
        notif.LayoutOrder = layoutOrder

        local notifLabel = notif:FindFirstChild("label")
        local notifBar = notif:FindFirstChild("AccentBar")
        local notifStrk = notif:FindFirstChildWhichIsA("UIStroke")

        local col = C.accent
        local col_key = "accent"
        if log_type == 2 then
            col = C.danger
            col_key = "danger"
        elseif log_type == 3 then
            col = C.warn
            col_key = "warn"
        elseif log_type == 4 then
            col = Color3.fromRGB(0, 255, 255) 
        end
        
        if log_type ~= 4 then
            rt(notifBar, "BackgroundColor3", col_key)
        else
            notifBar.BackgroundColor3 = col
        end

        local hexColor = string.format("#%02X%02X%02X", col.R*255, col.G*255, col.B*255)
        notifLabel.Text = string.format("<font color='%s'>[%s]</font> %s", hexColor, tostring(log), tostring(text))

        table.insert(active_notifications, notif)

        if #active_notifications > 10 then
            local oldest = table.remove(active_notifications, 1)
            if oldest then oldest:Destroy() end
        end

        notif.Position = UDim2.new(0.15, 0, 0, 0)
        env.tween(notif, 0.4, { BackgroundTransparency = 0.04, Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        pcall(function()
            local s = notif:FindFirstChildOfClass('UIStroke')
            if s then env.tween(s, 0.4, { Transparency = 0 }) end
        end)
        env.tween(notifBar, 0.4, { BackgroundTransparency = 0 })
        env.tween(notifLabel, 0.4, { TextTransparency = 0 })

        task.delay(4, function()
            if notif and notif.Parent then
                env.tween(notif, 0.4, { BackgroundTransparency = 1, Position = UDim2.new(0.15, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                pcall(function()
                    local s = notif:FindFirstChildOfClass('UIStroke')
                    if s then env.tween(s, 0.4, { Transparency = 1 }) end
                end)
                env.tween(notifBar, 0.4, { BackgroundTransparency = 1 })
                env.tween(notifLabel, 0.4, { TextTransparency = 1 })

                task.delay(0.45, function()
                    for i, v in ipairs(active_notifications) do
                        if v == notif then
                            table.remove(active_notifications, i)
                            break
                        end
                    end
                    if notif and notif.Parent then notif:Destroy() end
                end)
            end
        end)
    end

    return {
        gui = gui,
        notify = notify,
        template = template,
        container = container
    }
end

return { build = build }
