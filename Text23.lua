local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local invisOn = false
local savedPos = nil
local espPart = nil

-- FUNCIONES RAW EXACTAS
local function setTransparency(char, val)
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			p.Transparency = val
		end
	end
end

local function createESP(position)
	espPart = Instance.new("Part")
	espPart.Size = Vector3.new(2,2,2)
	espPart.Position = position
	espPart.Anchored = true
	espPart.CanCollide = false
	espPart.Transparency = 0.3
	espPart.BrickColor = BrickColor.new("Bright yellow")
	espPart.Material = Enum.Material.Neon
	espPart.Name = "InvisESP"
	espPart.Parent = workspace
end

local function removeESP()
	if espPart and espPart.Parent then
		espPart:Destroy()
		espPart = nil
	end
end

local function toggleInvis()
	local char = plr.Character
	if not char then return end

	invisOn = not invisOn

	if invisOn then
		setTransparency(char, 0.5)

		-- Guarda posición donde activaste
		savedPos = char.HumanoidRootPart.Position

		-- Crear la silla
		local Seat = Instance.new("Seat", workspace)
		Seat.Anchored = false
		Seat.CanCollide = false
		Seat.Name = "invischair"
		Seat.Transparency = 1
		Seat.Position = savedPos

		local Weld = Instance.new("Weld", Seat)
		Weld.Part0 = Seat
		Weld.Part1 = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")

		-- Crear ESP
		createESP(savedPos)

	else
		setTransparency(char, 0)
		if workspace:FindFirstChild("invischair") then
			workspace.invischair:Destroy()
		end
		removeESP()
	end
end

-- BOTÓN MOVIBLE EN PANTALLA
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = plr:WaitForChild("PlayerGui")

local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0, 120, 0, 50)
Button.Position = UDim2.new(0, 20, 0, 20)
Button.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Text = "Toggle desync"
Button.Parent = ScreenGui

-- ==========================
-- Drag seguro (copiado del segundo script)
-- ==========================
local dragging, dragInput, dragStart, startPos

Button.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Button.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

Button.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UIS.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		Button.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- CLICK / TOUCH REAL: ACTIVADO CON ACTIVATED
Button.Activated:Connect(toggleInvis)

-- OPCIONAL: mantener invisible al reaparecer
plr.CharacterAdded:Connect(function(char)
	task.wait(1)
	if invisOn then
		toggleInvis()
	end
end)
