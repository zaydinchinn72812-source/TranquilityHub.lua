local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local GUI = Instance.new("ScreenGui")
GUI.Name = "AdminPlayerPanel"
GUI.ResetOnSpawn = false
GUI.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(300, 360)
Main.Position = UDim2.new(0, 30, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.BorderSizePixel = 0
Main.Parent = GUI

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromRGB(150, 25, 25)
Header.Text = "ADMIN | PLAYERS"
Header.TextColor3 = Color3.new(1, 1, 1)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 16
Header.Parent = Main

local List = Instance.new("ScrollingFrame")
List.Position = UDim2.fromOffset(10, 50)
List.Size = UDim2.new(1, -20, 1, -60)
List.BackgroundTransparency = 1
List.BorderSizePixel = 0
List.ScrollBarThickness = 5
List.CanvasSize = UDim2.new()
List.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 5)
Layout.Parent = List

local ESPEnabled = true
local ESPs = {}

local function CreateESP(player)
    if player == LocalPlayer or ESPs[player] then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "AdminPlayerHighlight"
    highlight.FillTransparency = 1
    highlight.OutlineColor = Color3.fromRGB(255, 35, 35)
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Enabled = ESPEnabled

    local function CharacterAdded(character)
        highlight.Adornee = character
    end

    if player.Character then
        CharacterAdded(player.Character)
    end

    player.CharacterAdded:Connect(CharacterAdded)
    highlight.Parent = GUI
    ESPs[player] = highlight
end

local function RefreshList()
    for _, child in ipairs(List:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            CreateESP(player)

            local Button = Instance.new("TextButton")
            Button.Size = UDim2.new(1, -5, 0, 38)
            Button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            Button.TextColor3 = Color3.new(1, 1, 1)
            Button.Font = Enum.Font.Gotham
            Button.TextSize = 13
            Button.Text = player.DisplayName .. " (@" .. player.Name .. ")"
            Button.Parent = List

            Button.MouseButton1Click:Connect(function()
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")

                if humanoid then
                    workspace.CurrentCamera.CameraSubject = humanoid
                end
            end)
        end
    end

    task.wait()
    List.CanvasSize = UDim2.fromOffset(0, Layout.AbsoluteContentSize.Y)
end

Players.PlayerAdded:Connect(function(player)
    CreateESP(player)
    RefreshList()
end)

Players.PlayerRemoving:Connect(function(player)
    if ESPs[player] then
        ESPs[player]:Destroy()
        ESPs[player] = nil
    end
    RefreshList()
end)

RefreshList()
