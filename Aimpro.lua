-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Variables
local AimbotEnabled = false
local CurrentTarget = nil

-- GUI Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoAimbotGui"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- Главное меню
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.5, -110, 0.3, -80)
MainFrame.Size = UDim2.new(0, 220, 0, 140)
MainFrame.Active = true

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Шапка для перетаскивания меню
local TitleBar = Instance.new("TextButton")
TitleBar.Name = "TitleBar"
TitleBar.Parent = MainFrame
TitleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TitleBar.BorderSizePixel = 0
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.Font = Enum.Font.SourceSansBold
TitleBar.Text = "Auto Aimbot Menu"
TitleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleBar.TextSize = 16

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = TitleBar

-- Кнопка включения/выключения аима
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = MainFrame
ToggleButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
ToggleButton.BorderSizePixel = 0
ToggleButton.Position = UDim2.new(0.1, 0, 0.4, 0)
ToggleButton.Size = UDim2.new(0.8, 0, 0, 45)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "Aimbot: OFF"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 16

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 6)
ToggleCorner.Parent = ToggleButton

-- Перетаскивание меню пальцем
local dragging, dragInput, dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
		
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

TitleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- Переключение статуса аима
ToggleButton.MouseButton1Click:Connect(function()
	AimbotEnabled = not AimbotEnabled
	if AimbotEnabled then
		ToggleButton.Text = "Aimbot: ON"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
	else
		ToggleButton.Text = "Aimbot: OFF"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
		CurrentTarget = nil
	end
end)

-- Функция поиска ближайшего живого игрока
local function getClosestPlayer()
	local closestPart = nil
	local shortestDistance = math.huge
	local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
			
			if humanoid and rootPart and humanoid.Health > 0 then
				local isEnemy = true
				if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
					isEnemy = false
				end

				if isEnemy then
					local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
					if onScreen then
						local distance = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
						if distance < shortestDistance then
							shortestDistance = distance
							closestPart = rootPart
						end
					end
				end
			end
		end
	end

	return closestPart
end

-- Основной цикл автоматического аимбота
RunService.RenderStepped:Connect(function()
	if AimbotEnabled then
		-- Проверяем текущую цель на валидность (жива ли она)
		local targetValid = false
		if CurrentTarget and CurrentTarget.Parent then
			local humanoid = CurrentTarget.Parent:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				targetValid = true
			end
		end

		-- Если цель умерла или пропала, ищем новую автоматически
		if not targetValid then
			CurrentTarget = getClosestPlayer()
		end

		-- Наводим камеру
		if CurrentTarget then
			Camera.CFrame = CFrame.new(Camera.CFrame.Position, CurrentTarget.Position)
		end
	else
		CurrentTarget = nil
	end
end)
