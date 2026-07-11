--// Kombiniertes Roblox Skript mit zentralem GUI und Keybinds
--// Enthält Fly GUI V8 und Admin TP Hub Funktionen in einem Fenster

--// Services
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// Player & Character
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

--// Globale Variablen für Fly GUI V8
local flySpeed = 1
local flyTransparency = 0.75
local FLYING = false
local isFlyToggledOn = false
local useCFrameFly = false
local bodyGyro, bodyVelocity, CFloop, noclipConnection
local CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}

--// Globale Variablen für Admin TP Hub
local remote = ReplicatedStorage:FindFirstChild("AdminTeleportEvent")

--// Duplicate Prevention für das kombinierte Skript
if _G.CombinedRobloxScriptV4Loaded then return end
_G.CombinedRobloxScriptV4Loaded = true

--// GUI Creation
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CombinedRobloxGuiV4"
screenGui.Parent = playerGui
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true

local uiScale = Instance.new("UIScale", screenGui)

-- Haupt-Toggle-Button (oben Mitte, verschiebbar)
local mainToggleButton = Instance.new("TextButton")
mainToggleButton.Name = "MainToggleButton"
mainToggleButton.Size = UDim2.fromOffset(100, 30)
mainToggleButton.Position = UDim2.new(0.5, -50, 0, 0) -- Oben Mitte
mainToggleButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
mainToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
mainToggleButton.Text = "MENU"
mainToggleButton.Font = Enum.Font.GothamBold
mainToggleButton.TextSize = 16
mainToggleButton.Parent = screenGui
Instance.new("UICorner", mainToggleButton).CornerRadius = UDim.new(0, 8)

-- Haupt-Frame für den Inhalt (Fly GUI und TP Hub)
local combinedMainFrame = Instance.new("Frame")
combinedMainFrame.Name = "CombinedMainFrame"
combinedMainFrame.Parent = screenGui
combinedMainFrame.Size = UDim2.new(0, 300, 0, 450) -- Angepasste Größe
combinedMainFrame.Position = UDim2.new(0.5, -150, 0.5, -225) -- Mitte des Bildschirms
combinedMainFrame.BackgroundColor3 = Color3.fromRGB(30, 32, 35)
combinedMainFrame.BorderSizePixel = 0
combinedMainFrame.ClipsDescendants = true
combinedMainFrame.Visible = false -- Startet unsichtbar

Instance.new("UICorner", combinedMainFrame).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", combinedMainFrame).Thickness = 2; Instance.new("UIStroke", combinedMainFrame).Color = Color3.fromRGB(0, 0, 0)

local combinedHeaderFrame = Instance.new("Frame", combinedMainFrame)
combinedHeaderFrame.Size = UDim2.new(1, 0, 0, 40)
combinedHeaderFrame.BackgroundTransparency = 1

local combinedTitleLabel = Instance.new("TextLabel", combinedHeaderFrame)
combinedTitleLabel.Size = UDim2.new(1, -80, 1, 0)
combinedTitleLabel.BackgroundTransparency = 1
combinedTitleLabel.Font = Enum.Font.GothamBold
combinedTitleLabel.Text = "Combined Menu"
combinedTitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
combinedTitleLabel.TextSize = 18
combinedTitleLabel.TextXAlignment = Enum.TextXAlignment.Center

local combinedCloseButton = Instance.new("TextButton", combinedHeaderFrame)
combinedCloseButton.Size = UDim2.new(0, 12, 0, 12); combinedCloseButton.Position = UDim2.new(1, -22, 0.5, -6)
combinedCloseButton.BackgroundColor3 = Color3.fromRGB(231, 76, 60); combinedCloseButton.Text = ""
Instance.new("UICorner", combinedCloseButton).CornerRadius = UDim.new(1, 0)

local combinedMinimizeButton = Instance.new("TextButton", combinedHeaderFrame)
combinedMinimizeButton.Size = UDim2.new(0, 12, 0, 12); combinedMinimizeButton.Position = UDim2.new(1, -40, 0.5, -6)
combinedMinimizeButton.BackgroundColor3 = Color3.fromRGB(241, 196, 15); combinedMinimizeButton.Text = ""
Instance.new("UICorner", combinedMinimizeButton).CornerRadius = UDim.new(1, 0)

-- Fly GUI Section
local flySectionFrame = Instance.new("Frame", combinedMainFrame)
flySectionFrame.Name = "FlySection"
flySectionFrame.Size = UDim2.new(1, -20, 0, 180) -- Angepasste Größe
flySectionFrame.Position = UDim2.new(0, 10, 0, 50)
flySectionFrame.BackgroundColor3 = Color3.fromRGB(40, 42, 45)
flySectionFrame.BorderSizePixel = 0
Instance.new("UICorner", flySectionFrame).CornerRadius = UDim.new(0, 6)

local flySectionTitle = Instance.new("TextLabel", flySectionFrame)
flySectionTitle.Size = UDim2.new(1, 0, 0, 20)
flySectionTitle.BackgroundTransparency = 1
flySectionTitle.Font = Enum.Font.GothamBold
flySectionTitle.Text = "Fly Controls"
flySectionTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
flySectionTitle.TextSize = 16
flySectionTitle.TextXAlignment = Enum.TextXAlignment.Center
flySectionTitle.Position = UDim2.new(0,0,0,5)

local flyButton = Instance.new("TextButton", flySectionFrame)
flyButton.Size = UDim2.new(0.45, 0, 0, 30); flyButton.Position = UDim2.new(0.025, 0, 0, 30)
flyButton.BackgroundColor3 = Color3.fromRGB(44, 46, 51); flyButton.Font = Enum.Font.Gotham
flyButton.Text = "Fly"; flyButton.TextColor3 = Color3.fromRGB(255, 255, 255); flyButton.TextSize = 16
Instance.new("UICorner", flyButton).CornerRadius = UDim.new(0, 6)
local flyStroke = Instance.new("UIStroke", flyButton); flyStroke.Color = Color3.fromRGB(20, 20, 20)

local cframeToggle = Instance.new("TextButton", flySectionFrame)
cframeToggle.Size = UDim2.new(0.45, 0, 0, 30); cframeToggle.Position = UDim2.new(0.525, 0, 0, 30)
cframeToggle.BackgroundColor3 = Color3.fromRGB(44, 46, 51); cframeToggle.Font = Enum.Font.GothamBold
cframeToggle.Text = "CFrame Fly"; cframeToggle.TextColor3 = Color3.fromRGB(255, 255, 255); cframeToggle.TextSize = 12
Instance.new("UICorner", cframeToggle).CornerRadius = UDim.new(0, 4)
local cframeStroke = Instance.new("UIStroke", cframeToggle); cframeStroke.Color = Color3.fromRGB(20, 20, 20)

local speedSliderLabel = Instance.new("TextLabel", flySectionFrame)
speedSliderLabel.Size = UDim2.new(1, -20, 0, 20); speedSliderLabel.Position = UDim2.new(0, 10, 0, 70)
speedSliderLabel.BackgroundTransparency = 1; speedSliderLabel.Font = Enum.Font.Gotham
speedSliderLabel.Text = "Speed: 1"; speedSliderLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
speedSliderLabel.TextSize = 14; speedSliderLabel.TextXAlignment = Enum.TextXAlignment.Left

local speedSlider = Instance.new("Frame", flySectionFrame)
speedSlider.Size = UDim2.new(1, -20, 0, 6); speedSlider.Position = UDim2.new(0, 10, 0, 95)
speedSlider.BackgroundColor3 = Color3.fromRGB(20, 22, 25)
Instance.new("UICorner", speedSlider).CornerRadius = UDim.new(0, 3)

local sliderBar = Instance.new("Frame", speedSlider)
sliderBar.Size = UDim2.new(0, 0, 1, 0); sliderBar.BackgroundColor3 = Color3.fromRGB(114, 137, 218)
Instance.new("UICorner", sliderBar).CornerRadius = UDim.new(0, 3)

local sliderHandle = Instance.new("TextButton", speedSlider)
sliderHandle.Size = UDim2.new(0, 18, 0, 18); sliderHandle.Position = UDim2.new(0, -9, 0.5, -9)
sliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255); sliderHandle.Text = ""
Instance.new("UICorner", sliderHandle).CornerRadius = UDim.new(1, 0)

local transparencyLabel = Instance.new("TextLabel", flySectionFrame)
transparencyLabel.Size = UDim2.new(0.5, -15, 0, 30); transparencyLabel.Position = UDim2.new(0, 10, 0, 110)
transparencyLabel.BackgroundTransparency = 1; transparencyLabel.Font = Enum.Font.Gotham
transparencyLabel.Text = "Transparency:"; transparencyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
transparencyLabel.TextSize = 14; transparencyLabel.TextXAlignment = Enum.TextXAlignment.Left

local transparencyBox = Instance.new("TextBox", flySectionFrame)
transparencyBox.Size = UDim2.new(0.5, -15, 0, 30); transparencyBox.Position = UDim2.new(0.5, 5, 0, 110)
transparencyBox.BackgroundColor3 = Color3.fromRGB(20, 22, 25); transparencyBox.Font = Enum.Font.Gotham
transparencyBox.Text = tostring(flyTransparency); transparencyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
transparencyBox.TextSize = 14; transparencyBox.ClearTextOnFocus = false
Instance.new("UICorner", transparencyBox).CornerRadius = UDim.new(0, 4)

-- Admin TP Hub Section
local tpSectionFrame = Instance.new("Frame", combinedMainFrame)
tpSectionFrame.Name = "TPSection"
tpSectionFrame.Size = UDim2.new(1, -20, 0, 200) -- Angepasste Größe
tpSectionFrame.Position = UDim2.new(0, 10, 0, 240)
tpSectionFrame.BackgroundColor3 = Color3.fromRGB(40, 42, 45)
tpSectionFrame.BorderSizePixel = 0
Instance.new("UICorner", tpSectionFrame).CornerRadius = UDim.new(0, 6)

local tpSectionTitle = Instance.new("TextLabel", tpSectionFrame)
tpSectionTitle.Size = UDim2.new(1, 0, 0, 20)
tpSectionTitle.BackgroundTransparency = 1
tpSectionTitle.Font = Enum.Font.GothamBold
tpSectionTitle.Text = "Teleport Hub"
tpSectionTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
tpSectionTitle.TextSize = 16
tpSectionTitle.TextXAlignment = Enum.TextXAlignment.Center
tpSectionTitle.Position = UDim2.new(0,0,0,5)

local coordsBox = Instance.new("TextBox", tpSectionFrame)
coordsBox.Size = UDim2.new(1, -24, 0, 36)
coordsBox.Position = UDim2.new(0, 12, 0, 30)
coordsBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
coordsBox.TextColor3 = Color3.fromRGB(255, 255, 255)
coordsBox.PlaceholderText = "X, Y, Z"
coordsBox.Text = ""
coordsBox.ClearTextOnFocus = false
coordsBox.Font = Enum.Font.Gotham
coordsBox.TextSize = 14
coordsBox.Parent = tpSectionFrame
Instance.new("UICorner", coordsBox).CornerRadius = UDim.new(0, 8)

local copyBtn = Instance.new("TextButton", tpSectionFrame)
copyBtn.Size = UDim2.new(0.5, -16, 0, 36)
copyBtn.Position = UDim2.new(0, 12, 0, 70)
copyBtn.BackgroundColor3 = Color3.fromRGB(40, 60, 90)
copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
copyBtn.Text = "Location kopieren"
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 14
copyBtn.Parent = tpSectionFrame
Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 8)

local tpBtn = Instance.new("TextButton", tpSectionFrame)
tpBtn.Size = UDim2.new(0.5, -16, 0, 36)
tpBtn.Position = UDim2.new(0.5, 4, 0, 70)
tpBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 55)
tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tpBtn.Text = "Teleport"
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 14
tpBtn.Parent = tpSectionFrame
Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 8)

local hint = Instance.new("TextLabel", tpSectionFrame)
hint.BackgroundTransparency = 1
hint.Size = UDim2.new(1, -24, 0, 48)
hint.Position = UDim2.new(0, 12, 0, 110)
hint.TextWrapped = true
hint.TextXAlignment = Enum.TextXAlignment.Left
hint.TextYAlignment = Enum.TextYAlignment.Top
hint.Text = "Rechtsklick auf Teleport geht auch.\nFormat: X, Y, Z"
hint.TextColor3 = Color3.fromRGB(200, 200, 200)
hint.Font = Enum.Font.Gotham
hint.TextSize = 13
hint.Parent = tpSectionFrame

local status = Instance.new("TextLabel", tpSectionFrame)
status.BackgroundTransparency = 1
status.Size = UDim2.new(1, -24, 0, 24)
status.Position = UDim2.new(0, 12, 1, -30)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = ""
status.TextColor3 = Color3.fromRGB(180, 220, 180)
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.Parent = tpSectionFrame

--// Dragging Logic (General function for both GUIs)
local function makeDraggable(guiObject, dragHandle)
    local dragging = false; local dragStart, startPos
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, guiObject.Position
        end
    end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            guiObject.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Make the main toggle button draggable
makeDraggable(mainToggleButton, mainToggleButton)
-- Make the combined main frame draggable
makeDraggable(combinedMainFrame, combinedHeaderFrame)

--// Noclip Function (Fly GUI V8)
local function NoclipLoop()
    if character ~= nil then
        for _, child in pairs(character:GetDescendants()) do
            if child:IsA("BasePart") and child.CanCollide == true then child.CanCollide = false end
        end
    end
end

--// Flight Functions (Fly GUI V8)
local function startCFrameFlyLoop()
    if not character or not character:FindFirstChild("Head") then return end; FLYING = true
    local Head = character.Head; Head.Anchored = true
    CFloop = RunService.Heartbeat:Connect(function(deltaTime)
        local effectiveSpeed = flySpeed * 10; local moveDirection = humanoid.MoveDirection * (effectiveSpeed * deltaTime)
        local headCFrame, camera = Head.CFrame, workspace.CurrentCamera; local cameraCFrame = camera.CFrame
        local cameraOffset = headCFrame:ToObjectSpace(cameraCFrame).Position
        cameraCFrame = cameraCFrame * CFrame.new(-cameraOffset.X, -cameraOffset.Y, -cameraOffset.Z + 1)
        local cameraPosition, headPosition = cameraCFrame.Position, headCFrame.Position
        local objectSpaceVelocity = CFrame.new(cameraPosition, Vector3.new(headPosition.X, cameraPosition.Y, headPosition.Z)):VectorToObjectSpace(moveDirection)
        Head.CFrame = CFrame.new(headPosition) * (cameraCFrame - cameraPosition) * CFrame.new(objectSpaceVelocity)
    end)
end

local function startBodyMoverFlyLoop()
    if not character or not rootPart or not humanoid then return end; FLYING = true
    noclipConnection = RunService.Heartbeat:Connect(NoclipLoop)
    task.spawn(function()
        bodyGyro = Instance.new("BodyGyro", rootPart); bodyGyro.P = 9e4; bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9); bodyGyro.CFrame = rootPart.CFrame
        bodyVelocity = Instance.new("BodyVelocity", rootPart); bodyVelocity.Velocity = Vector3.new(0, 0, 0); bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        if humanoid then humanoid.PlatformStand = true end
        repeat
            task.wait()
            local camera = workspace.CurrentCamera
            local moveVector = ((camera.CFrame.LookVector * (CONTROL.F + CONTROL.B)) + ((camera.CFrame * CFrame.new((CONTROL.L + CONTROL.R), (CONTROL.Q + CONTROL.E) * 0.2, 0).p) - camera.CFrame.p))
            bodyVelocity.Velocity = moveVector.Magnitude > 0 and moveVector.Unit * flySpeed or Vector3.new(0,0,0)
            bodyGyro.CFrame = camera.CFrame
        until not FLYING or not rootPart.Parent
        if bodyGyro then bodyGyro:Destroy() end; if bodyVelocity then bodyVelocity:Destroy() end
        if humanoid and humanoid.Parent then humanoid.PlatformStand = false end
        CONTROL = {F=0,B=0,L=0,R=0,Q=0,E=0}
    end)
end

--// Helper Functions (Fly GUI V8)
local function updateSlider(input)
    local sliderWidth = speedSlider.AbsoluteSize.X; local newX = math.clamp(input.Position.X - speedSlider.AbsolutePosition.X, 0, sliderWidth)
    local percentage = newX / sliderWidth; flySpeed = 1 + (percentage * 499) 
    speedSliderLabel.Text = string.format("Speed: %.0f", flySpeed)
    sliderBar.Size = UDim2.new(percentage, 0, 1, 0); sliderHandle.Position = UDim2.new(percentage, -9, 0.5, -9)
end

local function setFlying(state)
    isFlyToggledOn = state
    if FLYING == state or not character or not character.Parent then return end
    flyButton.TextColor3 = state and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(255, 255, 255)
    flyStroke.Color = state and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(20, 20, 20)

    if state then
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.Transparency = flyTransparency end
        end
        if useCFrameFly then
            for _, part in ipairs(character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
            startCFrameFlyLoop()
        else
            startBodyMoverFlyLoop()
        end
    else
        FLYING = false
        if CFloop then CFloop:Disconnect(); CFloop = nil end
        if noclipConnection then noclipConnection:Disconnect(); noclipConnection = nil end
        if character and character:FindFirstChild("Head") then character.Head.Anchored = false end
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
                if part.Name ~= "HumanoidRootPart" then part.Transparency = 0 end
            end
        end
    end
end

--// Helper Functions (Admin TP Hub)
local function setStatus(text, good)
	status.Text = text or ""
	status.TextColor3 = good and Color3.fromRGB(180, 220, 180) or Color3.fromRGB(220, 180, 180)
end

local function getCharacterTP()
	local char = player.Character or player.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart")
	return char, hrp
end

local function getPositionText()
	local _, hrp = getCharacterTP()
	local p = hrp.Position
	return string.format("%.2f, %.2f, %.2f", p.X, p.Y, p.Z)
end

local function parseCoords(text)
	local cleaned = text:gsub("%s+", "")
	local x, y, z = cleaned:match("^([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)$")
	if not x then
		x, y, z = cleaned:match("^([%-%d%.]+);([%-%d%.]+);([%-%d%.]+)$")
	end
	if not x then
		x, y, z = cleaned:match("^([%-%d%.]+)%s+([%-%d%.]+)%s+([%-%d%.]+)$")
	end
	if x and y and z then
		return Vector3.new(tonumber(x), tonumber(y), tonumber(z))
	end
	return nil
end

local function tryClipboard(text)
	if typeof(setclipboard) == "function" then
		return pcall(function()
			setclipboard(text)
		end)
	end
	return false
end

local function doCopy()
	local text = getPositionText()
	coordsBox.Text = text

	if tryClipboard(text) then
		setStatus("Location kopiert.", true)
	else
		setStatus("Clipboard nicht verfügbar, aber Koordinaten im Feld.", true)
	end
end

local function doTeleport()
	local vec = parseCoords(coordsBox.Text)
	if not vec then
		setStatus("Ungültiges Format. Bitte X, Y, Z eingeben.", false)
		return
	end

	if remote and remote:IsA("RemoteEvent") then
		remote:FireServer(vec)
		setStatus("Teleport angefordert.", true)
		return
	end

	-- One-file fallback: local teleport
	local char = player.Character
	if not char then
		setStatus("Charakter nicht gefunden.", false)
		return
	end

	pcall(function()
		char:PivotTo(CFrame.new(vec + Vector3.new(0, 3, 0)))
	end)
	setStatus("Teleport ausgeführt.", true)
end

--// Keybind Handlers (Fly GUI V8 Movement)
local keyMap = {[Enum.KeyCode.W]="F",[Enum.KeyCode.S]="B",[Enum.KeyCode.A]="L",[Enum.KeyCode.D]="R",[Enum.KeyCode.Q]="Q",[Enum.KeyCode.E]=1}
local valueMap = {[Enum.KeyCode.W]=1,[Enum.KeyCode.S]=-1,[Enum.KeyCode.A]=-1,[Enum.KeyCode.D]=1,[Enum.KeyCode.Q]=-1,[Enum.KeyCode.E]=1}
UserInputService.InputBegan:Connect(function(input, gpe) if gpe or not keyMap[input.KeyCode] then return end CONTROL[keyMap[input.KeyCode]] = valueMap[input.KeyCode] end)
UserInputService.InputEnded:Connect(function(input) if keyMap[input.KeyCode] then CONTROL[keyMap[input.KeyCode]] = 0 end end)

--// New Keybind Handlers
UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    if gameProcessedEvent then return end

    if input.KeyCode == Enum.KeyCode.K then
        combinedMainFrame.Visible = not combinedMainFrame.Visible
    elseif input.KeyCode == Enum.KeyCode.F then
        setFlying(not isFlyToggledOn)
    elseif input.KeyCode == Enum.KeyCode.R then
        doTeleport()
    end
end)

--// Respawn Handler
player.CharacterAdded:Connect(function(newChar)
    if CFloop then CFloop:Disconnect(); CFloop = nil end
    if noclipConnection then noclipConnection:Disconnect(); noclipConnection = nil end
    FLYING = false; character = newChar
    humanoid = newChar:WaitForChild("Humanoid"); rootPart = newChar:WaitForChild("HumanoidRootPart")
    if isFlyToggledOn then setFlying(true) end
end)

--// GUI Interactions
mainToggleButton.MouseButton1Click:Connect(function()
    combinedMainFrame.Visible = not combinedMainFrame.Visible
end)

combinedCloseButton.MouseButton1Click:Connect(function()
    combinedMainFrame.Visible = false
end)

local isMinimizedCombined = false
combinedMinimizeButton.MouseButton1Click:Connect(function()
    isMinimizedCombined = not isMinimizedCombined
    flySectionFrame.Visible = not isMinimizedCombined
    tpSectionFrame.Visible = not isMinimizedCombined
    local targetSize = isMinimizedCombined and UDim2.new(0, 300, 0, 40) or UDim2.new(0, 300, 0, 450)
    TweenService:Create(combinedMainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Size = targetSize}):Play()
end)

flyButton.MouseButton1Click:Connect(function() setFlying(not isFlyToggledOn) end)
cframeToggle.MouseButton1Click:Connect(function()
    useCFrameFly = not useCFrameFly
    cframeToggle.TextColor3 = useCFrameFly and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(255, 255, 255)
    cframeStroke.Color = useCFrameFly and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(20, 20, 20)
end)

transparencyBox.FocusLost:Connect(function(enterPressed)
    local num = tonumber(transparencyBox.Text)
    if num and num >= 0 and num <= 1 then flyTransparency = num
        if FLYING then for _, part in ipairs(character:GetDescendants()) do if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.Transparency = flyTransparency end end end
    else transparencyBox.Text = tostring(flyTransparency) end
end)
local isDraggingSlider = false
sliderHandle.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then isDraggingSlider = true; updateSlider(input) end end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then isDraggingSlider = false end end)
UserInputService.InputChanged:Connect(function(input) if isDraggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then updateSlider(input) end end)

copyBtn.Activated:Connect(doCopy)
tpBtn.Activated:Connect(doTeleport)

if tpBtn.MouseButton2Click then
	tpBtn.MouseButton2Click:Connect(doTeleport)
end

-- Resizing (Combined Main Frame)
do
	local resizing = false
	local resizeStart
	local startSize

	local minSize = Vector2.new(320, 220)
	local maxSize = Vector2.new(900, 700)

	local function updateResize(input)
		local delta = input.Position - resizeStart
		local newX = math.clamp(startSize.X.Offset + delta.X, minSize.X, maxSize.X)
		local newY = math.clamp(startSize.Y.Offset + delta.Y, minSize.Y, maxSize.Y)
		combinedMainFrame.Size = UDim2.fromOffset(newX, newY)
	end

	combinedMainFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local mouse = UserInputService:GetMouseLocation()
			local absPos = combinedMainFrame.AbsolutePosition
			local absSize = combinedMainFrame.AbsoluteSize

			local nearBottomRight =
				mouse.X >= absPos.X + absSize.X - 25 and mouse.Y >= absPos.Y + absSize.Y - 25

			if nearBottomRight then
				resizing = true
				resizeStart = input.Position
				startSize = combinedMainFrame.Size

				local conn
				conn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						resizing = false
						conn:Disconnect()
						end
					end)
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
			updateResize(input)
		end
	end)
end
