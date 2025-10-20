-- ✅ Universal Admin Panel (PC + Mobile)
-- Автор: @wyoleu

local player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- === tween helper ===
local function tween(obj, props, time)
	TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), props):Play()
end

-- === VARIABLES ===
local flying, noclip, spinEnabled, espEnabled = false, false, false, false
local flightSpeed, spinSpeed = 50, 5
local moveDir = Vector3.zero
local flightParts = {}

-- === GUI ===
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name = "UniversalAdminPanel"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- === DRAG FUNCTION ===
local function makeDraggable(frame)
	local dragging, dragInput, startPos, startInputPos

	local function update(input)
		local delta = input.Position - startInputPos
		frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end

	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startInputPos = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	frame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

-- === MAIN BUTTON ===
local mainButton = Instance.new("TextButton", gui)
mainButton.Size = UDim2.new(0, 280, 0, 50)
mainButton.Position = UDim2.new(0.05, 0, 0.25, 0)
mainButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
mainButton.TextColor3 = Color3.new(1, 1, 1)
mainButton.Font = Enum.Font.GothamBold
mainButton.TextSize = 18
mainButton.Text = "Universal Admin Panel by wyoleu"
Instance.new("UICorner", mainButton)

makeDraggable(mainButton)

-- === PANEL ===
local panel = Instance.new("Frame", gui)
panel.Size = UDim2.new(0, 280, 0, 0)
panel.Position = UDim2.new(0.05, 0, 0.25, 60)
panel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
panel.Visible = false
Instance.new("UICorner", panel)

makeDraggable(panel)

-- === BUTTON CREATION ===
local buttons = {}
local function newButton(text, order, func)
	local btn = Instance.new("TextButton", panel)
	btn.Size = UDim2.new(1, -20, 0, 40)
	btn.Position = UDim2.new(0, 10, 0, 10 + (order - 1) * 45)
	btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 16
	btn.Text = text
	Instance.new("UICorner", btn)
	local ind = Instance.new("TextLabel", btn)
	ind.Size = UDim2.new(0, 60, 1, 0)
	ind.Position = UDim2.new(1, -70, 0, 0)
	ind.BackgroundTransparency = 1
	ind.Text = "OFF"
	ind.TextColor3 = Color3.fromRGB(255, 50, 50)
	ind.Font = Enum.Font.GothamBold
	btn.MouseButton1Click:Connect(func)
	buttons[text] = ind
	return btn
end

local function toggleIndicator(name, state)
	local ind = buttons[name]
	if ind then
		ind.Text = state and "ON" or "OFF"
		ind.TextColor3 = state and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50)
	end
end

-- === FLY FUNCTION ===
local function toggleFly()
	local char = player.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then return end
	local root = char.HumanoidRootPart
	flying = not flying
	toggleIndicator("Fly", flying)

	if flying then
		local align = Instance.new("AlignOrientation", root)
		align.MaxTorque = math.huge
		align.Responsiveness = 200
		align.Mode = Enum.OrientationAlignmentMode.OneAttachment
		local att = Instance.new("Attachment", root)
		align.Attachment0 = att

		local force = Instance.new("VectorForce", root)
		force.Force = Vector3.zero
		force.Attachment0 = att
		force.RelativeTo = Enum.ActuatorRelativeTo.World

		flightParts = {align = align, att = att, force = force}
	else
		for _, v in pairs(flightParts) do if v then v:Destroy() end end
		flightParts = {}
	end
end

-- === MOVEMENT CONTROLLER ===
local function flightController()
	if not flying or not player.Character or not flightParts.force then return end
	local cam = workspace.CurrentCamera
	local move = Vector3.zero

	if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.new(0,1,0) end

	flightParts.force.Force = move.Magnitude > 0 and move.Unit * flightSpeed * 50 or Vector3.zero
end

-- === NOCLIP ===
local function toggleNoClip()
	noclip = not noclip
	toggleIndicator("Noclip", noclip)
end

RunService.Stepped:Connect(function()
	if noclip and player.Character then
		for _, part in ipairs(player.Character:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = false end
		end
	end
end)

-- === SPIN ===
local spinEnabled, spinSpeed = false, 5
local function toggleSpin()
	spinEnabled = not spinEnabled
	toggleIndicator("Spin", spinEnabled)
end

-- === ESP ===
local function toggleESP()
	espEnabled = not espEnabled
	toggleIndicator("ESP (Wallhack)", espEnabled)
	for _, p in ipairs(game.Players:GetPlayers()) do
		if p ~= player and p.Character then
			local char = p.Character
			local highlight = char:FindFirstChild("ESPHighlight")
			if espEnabled then
				if not highlight then
					highlight = Instance.new("Highlight", char)
					highlight.Name = "ESPHighlight"
					highlight.FillTransparency = 1
					highlight.OutlineColor = Color3.fromRGB(255,0,0)
					highlight.OutlineTransparency = 0

					local head = char:FindFirstChild("Head")
					if head and not head:FindFirstChild("ESPName") then
						local tag = Instance.new("BillboardGui", head)
						tag.Name = "ESPName"
						tag.Size = UDim2.new(0,100,0,20)
						tag.AlwaysOnTop = true
						local lbl = Instance.new("TextLabel", tag)
						lbl.Size = UDim2.new(1,0,1,0)
						lbl.BackgroundTransparency = 1
						lbl.TextColor3 = Color3.new(1,0,0)
						lbl.Font = Enum.Font.GothamBold
						lbl.TextScaled = true
						lbl.Text = p.Name
					end
				end
			else
				if highlight then highlight:Destroy() end
				local head = char:FindFirstChild("Head")
				if head and head:FindFirstChild("ESPName") then head.ESPName:Destroy() end
			end
		end
	end
end

-- === BUTTONS ===
newButton("1. Fly", 1, toggleFly)
newButton("2. Noclip", 2, toggleNoClip)
newButton("3. Spin", 3, toggleSpin)
newButton("4. Spin +", 4, function() spinSpeed += 2 end)
newButton("5. Spin -", 5, function() spinSpeed = math.max(0, spinSpeed - 2) end)
newButton("6. ESP (Wallhack)", 6, toggleESP)
newButton("7. Fly Speed+", 7, function() flightSpeed += 10 end)
newButton("8. Fly Speed-", 8, function() flightSpeed = math.max(10, flightSpeed - 10) end)
newButton("9. Exit", 9, function() gui:Destroy() end)

-- === PANEL OPEN/CLOSE ===
mainButton.MouseButton1Click:Connect(function()
	if panel.Visible then
		tween(panel, {Size = UDim2.new(0,280,0,0)}, 0.3)
		task.wait(0.3)
		panel.Visible = false
	else
		panel.Visible = true
		panel.Size = UDim2.new(0,280,0,0)
		tween(panel, {Size = UDim2.new(0,280,0,420)}, 0.3)
	end
end)

-- === MAIN LOOP ===
RunService.Heartbeat:Connect(function()
	if spinEnabled and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		player.Character.HumanoidRootPart.CFrame *= CFrame.Angles(0, math.rad(spinSpeed), 0)
	end
	flightController()
end)

print("✅ Universal Admin Panel by wyoleu запущен успешно (PC + Mobile)")
