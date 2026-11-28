local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local NPCFolder = workspace:WaitForChild("TrainingNPCs")

local Enabled = {
    ESP = false,
    Target = false
}

local FOV = 150
local SelectedTarget = nil

local Gui = Instance.new("ScreenGui")
Gui.Name = "TrainingMenu"
Gui.ResetOnSpawn = false
Gui.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(260, 240)
Main.Position = UDim2.fromScale(0.35, 0.3)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Parent = Gui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
Header.Text = "TRAINING ASSIST"
Header.TextColor3 = Color3.new(1, 1, 1)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 15
Header.Parent = Main

Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 10)

local function Button(text, y)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, -20, 0, 32)
    B.Position = UDim2.fromOffset(10, y)
    B.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    B.TextColor3 = Color3.new(1, 1, 1)
    B.Text = text
    B.Font = Enum.Font.Gotham
    B.TextSize = 13
    B.BorderSizePixel = 0
    B.Parent = Main

    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 6)

    return B
end

local ESPButton = Button("ESP: OFF", 55)
local TargetButton = Button("TARGET SELECT: OFF", 95)
local FOVButton = Button("FOV: 150", 135)
local HideButton = Button("HIDE MENU", 180)

local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.fromOffset(110, 35)
OpenButton.Position = UDim2.fromOffset(15, 15)
OpenButton.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
OpenButton.Text = "OPEN MENU"
OpenButton.TextColor3 = Color3.new(1, 1, 1)
OpenButton.Visible = false
OpenButton.Parent = Gui

Instance.new("UICorner", OpenButton)

ESPButton.MouseButton1Click:Connect(function()
    Enabled.ESP = not Enabled.ESP
    ESPButton.Text = "ESP: " .. (Enabled.ESP and "ON" or "OFF")
end)

TargetButton.MouseButton1Click:Connect(function()
    Enabled.Target = not Enabled.Target
    TargetButton.Text = "TARGET SELECT: " .. (Enabled.Target and "ON" or "OFF")
end)

FOVButton.MouseButton1Click:Connect(function()
    FOV = FOV + 25

    if FOV > 300 then
        FOV = 50
    end

    FOVButton.Text = "FOV: " .. FOV
end)

HideButton.MouseButton1Click:Connect(function()
    Main.Visible = false
    OpenButton.Visible = true
end)

OpenButton.MouseButton1Click:Connect(function()
    Main.Visible = true
    OpenButton.Visible = false
end)

-- Draggable window

local Dragging = false
local DragStart
local StartPosition

Header.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = true
        DragStart = Input.Position
        StartPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if Dragging and Input.UserInputType == Enum.UserInputType.MouseMovement then
        local Delta = Input.Position - DragStart

        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + Delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + Delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
    end
end)

-- FOV Circle

local Circle = Instance.new("Frame")
Circle.AnchorPoint = Vector2.new(0.5, 0.5)
Circle.Position = UDim2.fromScale(0.5, 0.5)
Circle.Size = UDim2.fromOffset(FOV * 2, FOV * 2)
Circle.BackgroundTransparency = 1
Circle.Parent = Gui

Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

local Outline = Instance.new("UIStroke")
Outline.Color = Color3.fromRGB(255, 50, 50)
Outline.Thickness = 2
Outline.Parent = Circle

-- ESP Creation

local function CreateESP(NPC)
    local Highlight = Instance.new("Highlight")
    Highlight.Name = "TrainingESP"
    Highlight.FillTransparency = 1
    Highlight.OutlineColor = Color3.fromRGB(255, 50, 50)
    Highlight.Parent = NPC

    local Root = NPC:FindFirstChild("HumanoidRootPart")

    if not Root then
        Highlight:Destroy()
        return
    end

    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "TrainingName"
    Billboard.Size = UDim2.fromOffset(150, 30)
    Billboard.StudsOffset = Vector3.new(0, 3, 0)
    Billboard.AlwaysOnTop = true
    Billboard.Adornee = Root
    Billboard.Parent = NPC

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.fromScale(1, 1)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.TextStrokeTransparency = 0
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.Text = NPC.Name
    Label.Parent = Billboard
end

-- Main Update

RunService.RenderStepped:Connect(function()
    Camera = workspace.CurrentCamera

    Circle.Size = UDim2.fromOffset(FOV * 2, FOV * 2)
    Circle.Visible = Enabled.Target

    SelectedTarget = nil

    local Closest = FOV

    for _, NPC in ipairs(NPCFolder:GetChildren()) do
        local Humanoid = NPC:FindFirstChildOfClass("Humanoid")
        local Root = NPC:FindFirstChild("HumanoidRootPart")

        if Humanoid and Root and Humanoid.Health > 0 then

            local Highlight = NPC:FindFirstChild("TrainingESP")
            local Billboard = NPC:FindFirstChild("TrainingName")

            if Enabled.ESP then
                if not Highlight then
                    CreateESP(NPC)
                end
            else
                if Highlight then
                    Highlight:Destroy()
                end

                if Billboard then
                    Billboard:Destroy()
                end
            end

            local Position, Visible =
                Camera:WorldToViewportPoint(Root.Position)

            local Center = Camera.ViewportSize / 2

            local Distance = (
                Vector2.new(Position.X, Position.Y) - Center
            ).Magnitude

            if Enabled.Target and Visible and Distance < Closest then
                Closest = Distance
                SelectedTarget = NPC
            end
        end
    end

    -- NPC Camera Tracking

    if Enabled.Target and SelectedTarget then
        local Root = SelectedTarget:FindFirstChild("HumanoidRootPart")
        local Humanoid = SelectedTarget:FindFirstChildOfClass("Humanoid")

        if Root and Humanoid and Humanoid.Health > 0 then
            Camera.CFrame = CFrame.lookAt(
                Camera.CFrame.Position,
                Root.Position
            )
        else
            SelectedTarget = nil
        end
    end
end)
