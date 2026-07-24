--[[
    GooseSploit v4 — Command Box
    Floating command bar for user input.
]]

local UserInputService = game:GetService("UserInputService")

local function build(env)
    local mk = env.mk
    local rt = env.rt
    local C = env.C
    local IS_MOB = env.IS_MOB

    local gui = mk("ScreenGui", {
        Name = "GS_CmdBox",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = env.root
    })

    local width = IS_MOB and 400 or 340
    local height = IS_MOB and 56 or 38
    local posY = IS_MOB and UDim2.new(1, -56 - 90, 0, 0) or UDim2.new(0, 14, 0, 0)

    local container = mk("Frame", {
        Name = "Container",
        Size = UDim2.new(0, width, 0, height),
        Position = UDim2.new(0.5, -width / 2, posY.X.Scale, posY.X.Offset),
        BackgroundColor3 = Color3.new(1,1,1),
        Parent = gui
    })
    
    local uigradient = mk("UIGradient", {
        Color = ColorSequence.new(C.bg2, C.bg1),
        Rotation = 90,
        Parent = container
    })

    local radius = IS_MOB and 14 or 10
    env.corner(radius, container)

    local strk = env.stroke(C.accent, 1.2, container)
    rt(strk, "Color", "accent")

    local icon = mk("TextLabel", {
        Name = "Icon",
        Size = UDim2.new(0, height, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = ">",
        Font = Enum.Font.Code,
        TextSize = IS_MOB and 20 or 16,
        TextColor3 = C.accent,
        Parent = container
    })
    rt(icon, "TextColor3", "accent")

    local inputbox = mk("TextBox", {
        Name = "Input",
        Size = UDim2.new(1, -height - 10, 1, 0),
        Position = UDim2.new(0, height, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = "Type command...",
        Text = "",
        Font = Enum.Font.Gotham,
        TextSize = IS_MOB and 16 or 14,
        TextColor3 = C.text,
        PlaceholderColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = container
    })
    rt(inputbox, "TextColor3", "text")
    rt(inputbox, "PlaceholderColor3", "muted")

    inputbox.Focused:Connect(function()
        env.tween(strk, 0.2, { Thickness = 2 })
        strk.Color = C.accent2
        rt(strk, "Color", "accent2")
    end)

    inputbox.FocusLost:Connect(function(enterPressed)
        env.tween(strk, 0.2, { Thickness = 1.2 })
        strk.Color = C.accent
        rt(strk, "Color", "accent")

        if enterPressed then
            local text = inputbox.Text
            if text ~= "" then
                inputbox.Text = ""
                if env.on_submit then
                    pcall(env.on_submit, text)
                end
            end
        end
    end)

    local historyIndex = 0
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not inputbox:IsFocused() then return end
        if not env.history then return end
        
        local hLen = #env.history
        if hLen == 0 then return end

        if input.KeyCode == Enum.KeyCode.Up then
            historyIndex = historyIndex + 1
            if historyIndex > hLen then historyIndex = hLen end
            inputbox.Text = env.history[hLen - historyIndex + 1]
            inputbox.CursorPosition = #inputbox.Text + 1
        elseif input.KeyCode == Enum.KeyCode.Down then
            historyIndex = historyIndex - 1
            if historyIndex < 1 then
                historyIndex = 0
                inputbox.Text = ""
            else
                inputbox.Text = env.history[hLen - historyIndex + 1]
                inputbox.CursorPosition = #inputbox.Text + 1
            end
        end
    end)

    return {
        gui = gui,
        inputbox = inputbox,
        container = container
    }
end

return { build = build }
