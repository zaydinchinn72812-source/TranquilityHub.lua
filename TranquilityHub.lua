local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Settings = {
    ESP = false,
    LockOn = false,
    MaxDistance = 300,
    LockSpeed = 8
}

local Highlights = {}
local Target = nil

-- GUI

local GUI = Instance.new("ScreenGui")
GUI.Name = "TargetingMenu"
GUI.ResetOnSpawn = false
GUI.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(260, 190)
Main.Position = UDim2.new(0.5, -130, 0.5, -95)
Main.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
Main.BorderSizePixel = 0
Main.Parent = GUI

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(65, 65, 80)
Stroke.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 42)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
Title.Text = "PLAYER TARGETING"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = Main

Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 10)

local function CreateToggle(name, position, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -30, 0, 42)
    Button.Position = position
    Button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    Button.Text = ""
    Button.AutoButtonColor = false
    Button.Parent = Main

    Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 7)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.fromOffset(12, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Button

    local Switch = Instance.new("Frame")
    Switch.Size = UDim2.fromOffset(38, 20)
    Switch.Position = UDim2.new(1, -50, 0.5, -10)
    Switch.BackgroundColor3 = Color3.fromRGB(65, 65, 75)
    Switch.Parent = Button

    Instance.new("UICorner", Switch).CornerRadius = UDim.new(1, 0)

    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.fromOffset(14, 14)
    Dot.Position = UDim2.fromOffset(3, 3)
    Dot.BackgroundColor3 = Color3.new(1, 1, 1)
    Dot.Parent = Switch

    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    local Enabled = false

    local function Update()
        Switch.BackgroundColor3 = Enabled
            and Color3.fromRGB(65, 190, 115)
            or Color3.fromRGB(65, 65, 75)

        Dot.Position = Enabled
            and UDim2.fromOffset(21, 3)
            or UDim2.fromOffset(3, 3)

        callback(Enabled)
    end

    Button.MouseButton1Click:Connect(function()
        Enabled = not Enabled
        Update()
    end)

    return function(value)
        Enabled = value
        Update()
    end
end

-- ESP

local function RemoveESP(PlayerToRemove)
    if Highlights[PlayerToRemove] then
        Highlights[PlayerToRemove]:Destroy()
        Highlights[PlayerToRemove] = nil
    end
end

local function AddESP(OtherPlayer)
    if OtherPlayer == Player or not Settings.ESP then
        return
    end

    RemoveESP(OtherPlayer)

    local Character = OtherPlayer.Character
    if not Character then return end

    local Highlight = Instance.new("Highlight")
    Highlight.Adornee = Character
    Highlight.FillColor = Color3.fromRGB(255, 65, 65)
    Highlight.OutlineColor = Color3.new(1, 1, 1)
    Highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    Highlight.Parent = Character

    Highlights[OtherPlayer] = Highlight
end

local function UpdateESP()
    for _, OtherPlayer in ipairs(Players:GetPlayers()) do
        if Settings.ESP then
            AddESP(OtherPlayer)
        else
            RemoveESP(OtherPlayer)
        end
    end
end

local function SetupPlayer(OtherPlayer)
    OtherPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        AddESP(OtherPlayer)
    end)

    OtherPlayer.CharacterRemoving:Connect(function()
        RemoveESP(OtherPlayer)
    end)

    if Settings.ESP then
        AddESP(OtherPlayer)
    end
end

for _, OtherPlayer in ipairs(Players:GetPlayers()) do
    if OtherPlayer ~= Player then
        SetupPlayer(OtherPlayer)
    end
end

Players.PlayerAdded:Connect(SetupPlayer)
Players.PlayerRemoving:Connect(RemoveESP)

-- TARGET SELECTION

local function GetTarget()
    local Closest = nil
    local ShortestDistance = Settings.MaxDistance

    for _, OtherPlayer in ipairs(Players:GetPlayers()) do
        if OtherPlayer ~= Player and OtherPlayer.Character then
            local Character = OtherPlayer.Character
            local Humanoid = Character:FindFirstChildOfClass("Humanoid")
            local Root = Character:FindFirstChild("HumanoidRootPart")

            if Humanoid and Root and Humanoid.Health > 0 then
                local Position, Visible = Camera:WorldToViewportPoint(Root.Position)
                local Distance = (Root.Position - Camera.CFrame.Position).Magnitude

                if Visible and Position.Z > 0 and Distance < ShortestDistance then
                    local Params = RaycastParams.new()
                    Params.FilterType = Enum.RaycastFilterType.Exclude
                    Params.FilterDescendantsInstances = {Player.Character}

                    local Result = workspace:Raycast(
                        Camera.CFrame.Position,
                        Root.Position - Camera.CFrame.Position,
                        Params
                    )

                    if Result and Result.Instance:IsDescendantOf(Character) then
                        Closest = OtherPlayer
                        ShortestDistance = Distance
                    end
                end
            end
        end
    end

    return Closest
end

-- UI TOGGLES

CreateToggle("Player ESP", UDim2.fromOffset(15, 60), function(Value)
    Settings.ESP = Value
    UpdateESP()
end)

CreateToggle("Target Lock", UDim2.fromOffset(15, 112), function(Value)
    Settings.LockOn = Value
    Target = Value and GetTarget() or nil
end)

-- LOCK-ON CAMERA

RunService.RenderStepped:Connect(function(DeltaTime)
    if not Settings.LockOn then return end

    if not Target or not Target.Character then
        Target = GetTarget()
        return
    end

    local Root = Target.Character:FindFirstChild("HumanoidRootPart")
    local Humanoid = Target.Character:FindFirstChildOfClass("Humanoid")

    if not Root or not Humanoid or Humanoid.Health <= 0 then
        Target = GetTarget()
        return
    end

    local Position = Camera:WorldToViewportPoint(Root.Position)

    if Position.Z <= 0 then
        Target = GetTarget()
        return
    end

    local Direction = Root.Position - Camera.CFrame.Position
    local Goal = CFrame.lookAt(Camera.CFrame.Position, Root.Position)

    Camera.CFrame = Camera.CFrame:Lerp(
        Goal,
        math.clamp(DeltaTime * Settings.LockSpeed, 0, 1)
    )
end)

-- DRAGGING

local Dragging = false
local DragStart
local StartPosition

Title.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = true
        DragStart = Input.Position
        StartPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(Input)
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

UIS.InputEnded:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
    end
end)

-- HIDE MENU

UIS.InputBegan:Connect(function(Input, Processed)
    if not Processed and Input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)
