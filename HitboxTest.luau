local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer

local Settings = {
    Enabled = true,
    Range = 5,
    ShowHitbox = false
}

local purple = Color3.fromRGB(167, 139, 250)
local dark = Color3.fromRGB(16, 17, 23)
local white = Color3.fromRGB(255, 255, 255)

local gui = Instance.new("ScreenGui")
gui.Name = "HitboxControl"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function create(class, parent, properties)
    local object = Instance.new(class)

    for key, value in pairs(properties) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

local function round(object, radius)
    create("UICorner", object, {
        CornerRadius = UDim.new(0, radius)
    })
end

local panel = create("Frame", gui, {
    Size = UDim2.fromOffset(320, 300),
    Position = UDim2.new(0.5, -160, 0.5, -150),
    BackgroundColor3 = dark,
    BorderSizePixel = 0,
    Active = true,
    ClipsDescendants = true
})

round(panel, 12)

create("UIStroke", panel, {
    Color = purple,
    Transparency = 0.5,
    Thickness = 1
})

local function label(text, x, y, w, h, size)
    return create("TextLabel", panel, {
        Text = text,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1,
        TextColor3 = white,
        TextSize = size,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    })
end

local function button(text, x, y, w, h)
    local b = create("TextButton", panel, {
        Text = text,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        BackgroundColor3 = Color3.fromRGB(32, 33, 45),
        TextColor3 = white,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        BorderSizePixel = 0
    })

    round(b, 7)
    return b
end

local title = label("TUMBLE DASH", 16, 8, 240, 30, 20)

local subtitle = label(
    "HITBOX CONTROL  /  V1.0",
    16, 36, 280, 20, 11
)

subtitle.TextColor3 = purple

local minimize = button("-", 275, 10, 30, 28)

label("Hitbox Enabled", 16, 72, 170, 30, 14)

local toggle = button("ENABLED", 200, 72, 104, 30)

label("Punch Range", 16, 115, 200, 22, 13)

local valueLabel = label(
    "5.0 studs", 16, 139, 280, 35, 26
)

valueLabel.TextColor3 = purple

local track = create("Frame", panel, {
    Position = UDim2.fromOffset(20, 188),
    Size = UDim2.fromOffset(280, 8),
    BackgroundColor3 = Color3.fromRGB(48, 48, 62),
    BorderSizePixel = 0,
    Active = true
})

round(track, 8)

local fill = create("Frame", track, {
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = purple,
    BorderSizePixel = 0
})

round(fill, 8)

local knob = create("Frame", track, {
    Size = UDim2.fromOffset(18, 18),
    Position = UDim2.fromScale(0, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = purple,
    BorderSizePixel = 0,
    Active = true
})

round(knob, 20)

local show = button("Show Hitbox: OFF", 16, 218, 288, 30)
local reset = button("Reset Settings", 16, 257, 288, 28)

local function refresh()
    local percent = (Settings.Range - 5) / 25

    fill.Size = UDim2.fromScale(percent, 1)
    knob.Position = UDim2.fromScale(percent, 0.5)

    valueLabel.Text = string.format(
        "%.1f studs", Settings.Range
    )

    toggle.Text = Settings.Enabled
        and "ENABLED" or "DISABLED"

    toggle.BackgroundColor3 = Settings.Enabled
        and Color3.fromRGB(35, 130, 85)
        or Color3.fromRGB(130, 45, 55)

    show.Text = Settings.ShowHitbox
        and "Show Hitbox: ON"
        or "Show Hitbox: OFF"
end

local sliding = false

local function updateSlider(x)
    local percent = math.clamp(
        (x - track.AbsolutePosition.X)
        / track.AbsoluteSize.X,
        0, 1
    )

    Settings.Range = math.round(
        (5 + percent * 25) * 2
    ) / 2

    refresh()
end

local function startSlider(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        sliding = true
        updateSlider(input.Position.X)
    end
end

track.InputBegan:Connect(startSlider)
knob.InputBegan:Connect(startSlider)

toggle.Activated:Connect(function()
    Settings.Enabled = not Settings.Enabled
    refresh()
end)

show.Activated:Connect(function()
    Settings.ShowHitbox = not Settings.ShowHitbox
    refresh()
end)

reset.Activated:Connect(function()
    Settings.Enabled = true
    Settings.Range = 5
    Settings.ShowHitbox = false
    refresh()
end)

local minimized = false

minimize.Activated:Connect(function()
    minimized = not minimized

    panel.Size = UDim2.fromOffset(
        320, minimized and 60 or 300
    )

    minimize.Text = minimized and "+" or "-"
end)

local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        if sliding then
            updateSlider(input.Position.X)
        end

        if dragging then
            local delta = input.Position - dragStart

            panel.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        sliding = false
        dragging = false
    end
end)

refresh()
