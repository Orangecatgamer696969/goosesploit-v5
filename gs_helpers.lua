--[[
    gs_helpers.lua — GooseSploit UI Helper Functions
    Usage:  local H = require('gs_helpers').build(tween_service)
    H exposes: mk, corner, stroke, pad, tween, shadow, shimmer, glow, ripple, badge
--]]

local function build(ts)
    ts = ts or game:GetService('TweenService')

    -- Base instance factory — no pcall wrapping so errors surface immediately
    local function mk(cls, props, parent)
        local i = Instance.new(cls)
        for k, v in pairs(props) do i[k] = v end
        if parent then i.Parent = parent end
        return i
    end

    -- Rounded corners
    local function corner(r, p)
        mk('UICorner', {CornerRadius = UDim.new(0, r)}, p)
    end

    -- Border stroke
    local function stroke(c, t, p)
        mk('UIStroke', {Color = c, Thickness = t}, p)
    end

    -- Padding shorthand
    local function pad(l, r, t, b, p)
        mk('UIPadding', {
            PaddingLeft   = UDim.new(0, l or 0),
            PaddingRight  = UDim.new(0, r or 0),
            PaddingTop    = UDim.new(0, t or 0),
            PaddingBottom = UDim.new(0, b or 0),
        }, p)
    end

    -- Smooth tween wrapper
    local function tween(obj, dur, props, style, dir)
        if not obj or not (pcall(function() return obj.Parent end)) then return end
        ts:Create(obj, TweenInfo.new(
            dur,
            style or Enum.EasingStyle.Quint,
            dir   or Enum.EasingDirection.Out
        ), props):Play()
    end

    -- Drop shadow using sliced image
    local function shadow(parent, spread, alpha)
        if not parent then return end
        local s = mk('ImageLabel', {
            Name             = 'shadow',
            Size             = UDim2.new(1, spread*2, 1, spread*2),
            Position         = UDim2.new(0, -spread, 0, spread + 3),
            BackgroundTransparency = 1,
            Image            = 'rbxassetid://6014261993',
            ImageColor3      = Color3.fromRGB(0, 0, 0),
            ImageTransparency = alpha or 0.55,
            ScaleType        = Enum.ScaleType.Slice,
            SliceCenter      = Rect.new(49, 49, 450, 450),
            ZIndex           = parent.ZIndex - 1,
        }, parent)
        return s
    end

    -- Animated shimmer accent line (top of frame)
    local function shimmer(parent, c1, c2)
        local bar = mk('Frame', {
            Name = 'shimmer_bar',
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = c1, BorderSizePixel = 0,
        }, parent)
        corner(2, bar)
        mk('UIGradient', {Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0,   c1),
            ColorSequenceKeypoint.new(0.5, c2),
            ColorSequenceKeypoint.new(1,   c1),
        })}, bar)
        -- Animate the gradient offset to create sweep effect
        task.spawn(function()
            local g = bar:FindFirstChildOfClass('UIGradient')
            local dir = true
            while bar and bar.Parent and g and g.Parent do
                local target = dir and 45 or -45
                ts:Create(g, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {Rotation = target}):Play()
                dir = not dir
                task.wait(2)
            end
        end)
        return bar
    end

    -- Soft glow halo behind a frame
    local function glow(parent, col, spread, alpha)
        local g = mk('ImageLabel', {
            Name = 'glow',
            Size = UDim2.new(1, spread*2, 1, spread*2),
            Position = UDim2.new(0, -spread, 0, -spread),
            BackgroundTransparency = 1,
            Image = 'rbxassetid://5028857084',
            ImageColor3 = col,
            ImageTransparency = alpha or 0.6,
            ZIndex = parent.ZIndex - 1,
            ScaleType = Enum.ScaleType.Stretch,
        }, parent)
        return g
    end

    -- Click ripple effect (brief flash circle)
    local function ripple(parent, col)
        local r = mk('Frame', {
            Size = UDim2.new(0, 0, 0, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = col or Color3.fromRGB(255,255,255),
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            ZIndex = (parent.ZIndex or 1) + 5,
        }, parent)
        corner(999, r)
        local sz = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2.5
        ts:Create(r, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, sz, 0, sz),
            BackgroundTransparency = 1,
        }):Play()
        task.delay(0.4, function() if r and r.Parent then r:Destroy() end end)
    end

    -- Small colored badge label (numbers, status dots)
    local function badge(parent, text, col, x, y)
        local b = mk('Frame', {
            Size = UDim2.new(0, 18, 0, 18),
            Position = UDim2.new(1, x or -6, 0, y or -6),
            BackgroundColor3 = col,
            BorderSizePixel = 0,
            ZIndex = (parent.ZIndex or 1) + 3,
        }, parent)
        corner(9, b)
        mk('TextLabel', {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(text),
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
        }, b)
        return b
    end

    -- Divider line
    local function divider(parent, col)
        local d = mk('Frame', {
            Size = UDim2.new(1, -24, 0, 1),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundColor3 = col,
            BorderSizePixel = 0,
        }, parent)
        mk('UIGradient', {Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(0,0,0)),
            ColorSequenceKeypoint.new(0.5, col),
            ColorSequenceKeypoint.new(1, Color3.new(0,0,0)),
        }), Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1),
        })}, d)
        return d
    end

    return {
        mk       = mk,
        corner   = corner,
        stroke   = stroke,
        pad      = pad,
        tween    = tween,
        shadow   = shadow,
        shimmer  = shimmer,
        glow     = glow,
        ripple   = ripple,
        badge    = badge,
        divider  = divider,
    }
end

return { build = build }
