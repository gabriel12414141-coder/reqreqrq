local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove painel anterior
local antigo = playerGui:FindFirstChild("FruitFinder")
if antigo then
	antigo:Destroy()
end

-- =========================
-- GUI
-- =========================

local gui = Instance.new("ScreenGui")
gui.Name = "FruitFinder"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(380, 420)
frame.Position = UDim2.fromOffset(25, 100)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

-- Título
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundTransparency = 1
title.Text = "🍎 FRUTAS SPAWNADAS"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 21
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Lista
local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(10, 60)
list.Size = UDim2.new(1, -20, 1, -70)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = list

-- =========================
-- POSIÇÃO
-- =========================

local function getPosition(obj)

	if obj:IsA("Model") then
		return obj:GetPivot().Position
	end

	if obj:IsA("BasePart") then
		return obj.Position
	end

	return nil
end

-- =========================
-- ATUALIZAR FRUTAS
-- =========================

local function atualizar()

	-- Limpa a lista
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local encontradas = {}

	-- Procura TODO o Workspace
	for _, obj in ipairs(workspace:GetDescendants()) do

		-- Verifica o nome REAL do objeto
		if string.find(obj.Name:lower(), "fruit", 1, true) then

			local pos = getPosition(obj)

			if pos then

				-- Evita mostrar partes internas repetidas
				local nome = obj.Name

				if not encontradas[nome] then

					encontradas[nome] = true

					local item = Instance.new("TextLabel")

					item.Size = UDim2.new(1, -5, 0, 70)
					item.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
					item.BorderSizePixel = 0

					item.Text = string.format(
						"🍎 %s\n📍 X: %.0f | Y: %.0f | Z: %.0f",
						nome,
						pos.X,
						pos.Y,
						pos.Z
					)

					item.TextColor3 = Color3.new(1, 1, 1)
					item.TextSize = 16
					item.Font = Enum.Font.Gotham
					item.TextXAlignment = Enum.TextXAlignment.Left
					item.TextYAlignment = Enum.TextYAlignment.Center

					item.Parent = list

					local itemCorner = Instance.new("UICorner")
					itemCorner.CornerRadius = UDim.new(0, 8)
					itemCorner.Parent = item

				end
			end
		end
	end

	-- Nenhuma encontrada
	if next(encontradas) == nil then

		local vazio = Instance.new("TextLabel")

		vazio.Size = UDim2.new(1, -5, 0, 50)
		vazio.BackgroundTransparency = 1
		vazio.Text = "Nenhuma fruta spawnada."
		vazio.TextColor3 = Color3.fromRGB(180, 180, 180)
		vazio.TextSize = 16
		vazio.Font = Enum.Font.Gotham

		vazio.Parent = list
	end

	list.CanvasSize = UDim2.new(
		0,
		0,
		0,
		layout.AbsoluteContentSize.Y + 10
	)
end

-- =========================
-- ATUALIZA AUTOMATICAMENTE
-- =========================

task.spawn(function()

	while gui.Parent do
		atualizar()
		task.wait(1)
	end

end)

-- =========================
-- ARRASTAR PAINEL
-- =========================

local arrastando = false
local inicioMouse
local inicioFrame

title.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1 then

		arrastando = true
		inicioMouse = input.Position
		inicioFrame = frame.Position

	end

end)

UserInputService.InputEnded:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		arrastando = false
	end

end)

UserInputService.InputChanged:Connect(function(input)

	if arrastando and input.UserInputType == Enum.UserInputType.MouseMovement then

		local delta = input.Position - inicioMouse

		frame.Position = UDim2.new(
			inicioFrame.X.Scale,
			inicioFrame.X.Offset + delta.X,

			inicioFrame.Y.Scale,
			inicioFrame.Y.Offset + delta.Y
		)

	end

end)

atualizar()