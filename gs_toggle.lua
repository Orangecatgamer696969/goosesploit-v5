--[[
    GooseSploit v4 — Toggle Button
    Floating goose toggle button. Draggable. Short tap = menu toggle, long hold (≥0.35s) = sidebar toggle.
]]

local function build(env)
    local root = env.root
    local C = env.C
    local rt = env.rt
    local mk = env.mk
    local corner = env.corner
    local stroke = env.stroke
    local shadow = env.shadow
    local tween = env.tween
    local glow = env.glow
    local ts = env.ts
    local IS_MOB = env.IS_MOB
    
    local uis = game:GetService("UserInputService")
    
    local size = IS_MOB and 58 or 48
    local rad = IS_MOB and 18 or 14
    local s_thick = IS_MOB and 2 or 1.5
    
    local gui = mk("ScreenGui", {
        Name = "GooseToggleGui",
        Parent = root,
        DisplayOrder = 998,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    
    local btn = mk("TextButton", {
        Name = "ToggleBtn",
        Parent = gui,
        Size = UDim2.new(0, size, 0, size),
        Position = UDim2.new(1, -(size + 20), 0.5, -size/2),
        BackgroundColor3 = C.bg1,
        Text = "GS",
        Font = Enum.Font.GothamBold,
        TextSize = IS_MOB and 18 or 15,
        TextColor3 = C.text,
        AutoButtonColor = false,
        ClipsDescendants = false
    })
    rt(btn, "TextColor3", "text")
    
    rt(btn, "BackgroundColor3", "bg1")
    corner(rad, btn)
    stroke(C.accent, s_thick, btn)
    shadow(btn, 14, 0.45)
    
    -- Neon glow ring behind button
    local glow_img = mk("ImageLabel", {
        Name = "NeonGlow",
        Parent = btn,
        Size = UDim2.new(1, 40, 1, 40),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = "rbxassetid://5028857084",
        ImageColor3 = C.accent,
        ImageTransparency = 0.5,
        ZIndex = -1
    })
    rt(glow_img, "ImageColor3", "accent")
    
    -- Pulsing glow animation on button background
    task.spawn(function()
        local t = 0
        while true do
            t = t + task.wait()
            local sine = (math.sin(t * math.pi / 1.4) + 1) / 2
            glow_img.ImageTransparency = 0.4 + (0.4 * sine)
        end
    end)
    
    -- Dragging logic
    local dragging = false
    local dragInput
    local dragStart
    local startPos
    
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    btn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    uis.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    -- Tap detection
    local pressTick = 0
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            pressTick = tick()
        end
    end)
    
    btn.Activated:Connect(function()
        local held = tick() - pressTick
        if held >= 0.35 then
            -- Visual feedback long press
            tween(btn, 0.1, {BackgroundColor3 = C.accent2})
            task.delay(0.1, function() tween(btn, 0.2, {BackgroundColor3 = C.bg1}) end)
            if env.on_long_press then env.on_long_press() end
        else
            -- Visual feedback tap
            tween(btn, 0.1, {BackgroundColor3 = C.accent})
            task.delay(0.1, function() tween(btn, 0.2, {BackgroundColor3 = C.bg1}) end)
            if env.on_tap then env.on_tap() end
        end
    end)
    
    return {
        gui = gui,
        button = btn
    }
end

return { build = build }
