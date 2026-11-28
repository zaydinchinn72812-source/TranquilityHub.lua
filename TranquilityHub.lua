local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local ESPEnabled = true
local ESPs = {}
local SelectedPlayer = nil

local GUI = Instance.new("ScreenGui")
GUI.Name = "AdminPlayerPanel"
GUI.ResetOnSpawn = false
GUI.Enabled = true
GUI.DisplayOrder = 100
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(300, 380)
Main.Position = UDim2.new(0, 30, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.BorderSizePixel = 0
Main.Visible = true
Main.Active = true
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = Main

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = Color3.fromRGB(150, 25, 25)
Header.Text = "ADMIN | PLAYERS"
Header.TextColor3 = Color3.new(1, 1, 1)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 16
Header.Active = true
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 8)
HeaderCorner.Parent = Header

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(35, 30)
Close.Position = UDim2.new(1, -40, 0, 6)
Close.BackgroundColor3 = Color3.fromRGB(90, 15, 15)
Close.Text = "X"
Close.TextColor3 = Color3.new(1, 1, 1)
Close.Font = Enum.Font.GothamBold
Close.TextSize = 14
Close.Parent = Header

local List = Instance.new("ScrollingFrame")
List.Position = UDim2.fromOffset(10, 95)
List.Size = UDim2.new(1, -20, 1, -105)
List.BackgroundTransparency = 1
List.BorderSizePixel = 0
List.ScrollBarThickness = 5
List.AutomaticCanvasSize = Enum.AutomaticSize.Y
List.CanvasSize = UDim2.new()
List.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 5)
Layout.SortOrder = Enum.SortOrder.Name
Layout.Parent = List

local Count = Instance.new("TextLabel")
Count.Position = UDim2.fromOffset(10, 48)
Count.Size = UDim2.new(1, -20, 0, 35)
Count.BackgroundTransparency = 1
Count.TextColor3 = Color3.fromRGB(200, 200, 200)
Count.Text = "Players: 0"
Count.Font = Enum.Font.Gotham
Count.TextSize = 13
Count.TextXAlignment = Enum.TextXAlignment.Left
Count.Parent = Main

local function CreateESP(player)
    if player == LocalPlayer or ESPs[player] then
        return
    end

    local Highlight = Instance.new("Highlight")
    Highlight.Name = "AdminPlayerHighlight"
    Highlight.FillTransparency = 1
    Highlight.OutlineColor = Color3.fromRGB(255, 35, 35)
    Highlight.OutlineTransparency = 0
    Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    Highlight.Enabled = ESPEnabled
    Highlight.Parent = GUI

    local function CharacterAdded(character)
        Highlight.Adornee = character
    end

    if player.Character then
        CharacterAdded(player.Character)
    end

    player.CharacterAdded:Connect(CharacterAdded)

    ESPs[player] = Highlight
end

local function RefreshList()
    for _, child in ipairs(List:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    local count = 0

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            count += 1
            CreateESP(player)

            local Button = Instance.new("TextButton")
            Button.Name = player.Name
            Button.Size = UDim2.new(1, -5, 0, 40)
            Button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            Button.TextColor3 = Color3.new(1, 1, 1)
            Button.Font = Enum.Font.Gotham
            Button.TextSize = 13
            Button.Text = player.DisplayName .. " (@" .. player.Name .. ")"
            Button.Parent = List

            local ButtonCorner = Instance.new("UICorner")
            ButtonCorner.CornerRadius = UDim.new(0, 5)
            ButtonCorner.Parent = Button

            Button.MouseButton1Click:Connect(function()
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")

                if humanoid then
                    SelectedPlayer = player
                    workspace.CurrentCamera.CameraSubject = humanoid
                end
            end)
        end
    end

    Count.Text = "Players: " .. count
end

local function ToggleESP()
    ESPEnabled = not ESPEnabled

    for _, highlight in pairs(ESPs) do
        highlight.Enabled = ESPEnabled
    end
end

local ESPButton = Instance.new("TextButton")
ESPButton.Position = UDim2.new(1, -110, 0, 48)
ESPButton.Size = UDim2.fromOffset(100, 30)
ESPButton.BackgroundColor3 = Color3.fromRGB(100, 25, 25)
ESPButton.Text = "ESP: ON"
ESPButton.TextColor3 = Color3.new(1, 1, 1)
ESPButton.Font = Enum.Font.GothamBold
ESPButton.TextSize = 12
ESPButton.Parent = Main

ESPButton.MouseButton1Click:Connect(function()
    ToggleESP()
    ESPButton.Text = ESPEnabled and "ESP: ON" or "ESP: OFF"
end)

local function MakeDraggable(frame, dragArea)
    local dragging = false
    local dragStart
    local startPosition

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPosition = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart

            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

MakeDraggable(Main, Header)

local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.fromOffset(85, 35)
OpenButton.Position = UDim2.fromOffset(20, 20)
OpenButton.BackgroundColor3 = Color3.fromRGB(150, 25, 25)
OpenButton.Text = "OPEN ADMIN"
OpenButton.TextColor3 = Color3.new(1, 1, 1)
OpenButton.Font = Enum.Font.GothamBold
OpenButton.TextSize = 11
OpenButton.Visible = false
OpenButton.Parent = GUI

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
    OpenButton.Visible = true
end)

OpenButton.MouseButton1Click:Connect(function()
    Main.Visible = true
    OpenButton.Visible = false
end)

Players.PlayerAdded:Connect(function(player)
    CreateESP(player)
    RefreshList()
end)

Players.PlayerRemoving:Connect(function(player)
    if ESPs[player] then
        ESPs[player]:Destroy()
        ESPs[player] = nil
    end

    if SelectedPlayer == player then
        SelectedPlayer = nil
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            workspace.CurrentCamera.CameraSubject = humanoid
        end
    end

    RefreshList()
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)

    if not SelectedPlayer then
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if humanoid then
            workspace.CurrentCamera.CameraSubject = humanoid
        end
    end
end)

RefreshList()
