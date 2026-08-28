-- Fishing Catch Delay Controller
-- Delta-ready client test for your own Roblox game.
-- Slider + ON/OFF.
-- Uses the same CatchDelay pattern from the supplied reference.
-- IMPORTANT: this does not fake server rewards or call unknown fishing remotes.

local Players = game:GetService("Players")
local player = Players.LocalPlayer

_G.AutoFish = false
_G.CatchDelay = 1.0

local MIN_DELAY = 0.5
local MAX_DELAY = 7.5
local STEP = 0.1

local function notify(msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Fishing Controller",
            Text = msg,
            Duration = 3
        })
    end)
    print("[Fishing Controller] " .. msg)
end

-- Mobile draggable UI
local gui = Instance.new("ScreenGui")
gui.Name = "FishingCatchDelayUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.new(0, 300, 0, 175)
frame.Position = UDim2.new(0.5, -150, 0.25, 0)
frame.Active = true
frame.BackgroundTransparency = 0.12
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 38)
title.Position = UDim2.new(0, 12, 0, 4)
title.BackgroundTransparency = 1
title.Text = "🎣 Fishing Controller"
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 32, 0, 32)
close.Position = UDim2.new(1, -37, 0, 7)
close.Text = "×"
close.TextSize = 22
close.Parent = frame

local delayText = Instance.new("TextLabel")
delayText.Size = UDim2.new(1, -24, 0, 28)
delayText.Position = UDim2.new(0, 12, 0, 45)
delayText.BackgroundTransparency = 1
delayText.TextXAlignment = Enum.TextXAlignment.Left
delayText.TextSize = 16
delayText.Parent = frame

local sliderBack = Instance.new("Frame")
sliderBack.Size = UDim2.new(1, -35, 0, 8)
sliderBack.Position = UDim2.new(0, 18, 0, 82)
sliderBack.BackgroundTransparency = 0.2
sliderBack.Parent = frame

local sliderCorner = Instance.new("UICorner")
sliderCorner.CornerRadius = UDim.new(1, 0)
sliderCorner.Parent = sliderBack

local knob = Instance.new("TextButton")
knob.Size = UDim2.new(0, 24, 0, 24)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Text = ""
knob.Position = UDim2.new(0, 0, 0.5, 0)
knob.Parent = sliderBack

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -35, 0, 40)
toggle.Position = UDim2.new(0, 18, 0, 112)
toggle.TextSize = 17
toggle.Parent = frame

local function updateSlider(x)
    local left = sliderBack.AbsolutePosition.X
    local width = sliderBack.AbsoluteSize.X
    local alpha = math.clamp((x - left) / width, 0, 1)

    local value = MIN_DELAY + (MAX_DELAY - MIN_DELAY) * alpha
    value = math.floor(value / STEP + 0.5) * STEP
    value = math.clamp(value, MIN_DELAY, MAX_DELAY)

    _G.CatchDelay = value
    knob.Position = UDim2.new(alpha, 0, 0.5, 0)
    delayText.Text = string.format("Catch Delay: %.1f detik", value)
end

local draggingSlider = false

knob.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = true
    end
end)

sliderBack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = true
        updateSlider(input.Position.X)
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if draggingSlider and
        (input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
        updateSlider(input.Position.X)
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = false
    end
end)

local function updateToggle()
    toggle.Text = _G.AutoFish and "AUTO FISH: ON" or "AUTO FISH: OFF"
end

toggle.Activated:Connect(function()
    _G.AutoFish = not _G.AutoFish
    updateToggle()

    notify(_G.AutoFish and
        string.format("Auto Fish ON — %.1fs", _G.CatchDelay) or
        "Auto Fish OFF")
end)

-- Drag panel with finger or mouse using the title/header.
local draggingPanel = false
local dragStart
local startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingPanel = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if not draggingPanel then return end

    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement then

        local delta = input.Position - dragStart

        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingPanel = false
    end
end)

close.Activated:Connect(function()
    _G.AutoFish = false
    gui:Destroy()
end)

updateSlider(sliderBack.AbsolutePosition.X +
    sliderBack.AbsoluteSize.X * ((1.0 - MIN_DELAY) / (MAX_DELAY - MIN_DELAY)))

updateToggle()

getgenv().GetFishingCatchDelay = function()
    return _G.CatchDelay or 1.0
end

getgenv().IsFishingEnabled = function()
    return _G.AutoFish == true
end

getgenv().StopFishingDelayUI = function()
    _G.AutoFish = false
    if gui then
        gui:Destroy()
    end
end

print("====================================")
print(" Fishing Controller UI AKTIF")
print(" Catch Delay: 0.5s - 7.5s")
print(" Panel dapat digeser dengan jari")
print(" ON/OFF Auto Fish")
print("====================================")
