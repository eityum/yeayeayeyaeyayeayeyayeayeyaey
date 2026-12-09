-- These people are walking by themselfes, they're gonna get hurt!! let me control them!!
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ControllerGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 500)
frame.Position = UDim2.new(0.5, -130, 0.5, -250)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "Target Controller"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = frame

local dragging = false
local dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -20, 0, 180)
listFrame.Position = UDim2.new(0, 10, 0, 45)
listFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
listFrame.BorderSizePixel = 0
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.Parent = frame

local listLayout = Instance.new("UIListLayout", listFrame)
listLayout.Padding = UDim.new(0, 4)

local selectedPlayer = nil
local rows = {}

local function refreshList()
    for _, r in ipairs(rows) do r:Destroy() end
    rows = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, -8, 0, 30)
            row.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            row.Text = "  " .. p.Name
            row.TextColor3 = Color3.fromRGB(255, 255, 255)
            row.Font = Enum.Font.Gotham
            row.TextSize = 12
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.BorderSizePixel = 0
            row.Parent = listFrame
            
            row.MouseButton1Click:Connect(function()
                for _, r in ipairs(rows) do r.BackgroundColor3 = Color3.fromRGB(60, 60, 60) end
                row.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
                selectedPlayer = p
            end)
            table.insert(rows, row)
        end
    end
    listFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 8)
end

refreshList()
Players.PlayerAdded:Connect(refreshList)
Players.PlayerRemoving:Connect(refreshList)

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.5, -15, 0, 30)
speedBox.Position = UDim2.new(0, 10, 0, 235)
speedBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
speedBox.Text = "16"
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.Font = Enum.Font.Gotham
speedBox.TextSize = 12
speedBox.PlaceholderText = "Speed"
speedBox.Parent = frame

local snapBox = Instance.new("TextBox")
snapBox.Size = UDim2.new(0.5, -15, 0, 30)
snapBox.Position = UDim2.new(0.5, 5, 0, 235)
snapBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
snapBox.Text = "10"
snapBox.TextColor3 = Color3.fromRGB(255, 255, 255)
snapBox.Font = Enum.Font.Gotham
snapBox.TextSize = 12
snapBox.PlaceholderText = "Snap"
snapBox.Parent = frame

local controlBtn = Instance.new("TextButton")
controlBtn.Size = UDim2.new(1, -20, 0, 35)
controlBtn.Position = UDim2.new(0, 10, 0, 275)
controlBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
controlBtn.Text = "TAKE CONTROL (WALK)"
controlBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
controlBtn.Font = Enum.Font.GothamBold
controlBtn.TextSize = 14
controlBtn.Parent = frame

local flyBtn = Instance.new("TextButton")
flyBtn.Size = UDim2.new(1, -20, 0, 35)
flyBtn.Position = UDim2.new(0, 10, 0, 315)
flyBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 200)
flyBtn.Text = "FLY THE GUY"
flyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyBtn.Font = Enum.Font.GothamBold
flyBtn.TextSize = 14
flyBtn.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 40)
status.Position = UDim2.new(0, 10, 0, 360)
status.BackgroundTransparency = 1
status.Text = "Select a player."
status.TextColor3 = Color3.fromRGB(200, 200, 200)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextWrapped = true
status.Parent = frame

local isControlling = false
local isFlying = false
local targetPlayer = nil
local myPlatform = nil
local myBlock = nil
local CustomSpeed = 16
local SnapSpeed = 10
local Camera = workspace.CurrentCamera

local targetPos = Vector3.zero
local targetRot = CFrame.new()
local blockOffset = CFrame.new()
local myOriginalPos = CFrame.new()

local function stopAction()
    isControlling = false
    isFlying = false
    if myPlatform then myPlatform:Destroy() myPlatform = nil end
    
    if myBlock then 
        local model = myBlock:FindFirstAncestorOfClass("Model")
        local targetToDelete = model or myBlock
        pcall(function() RS.Remotes.DeleteAsset:InvokeServer(targetToDelete) end)
        targetToDelete:Destroy()
        myBlock = nil 
    end
    
    Camera.CameraType = Enum.CameraType.Custom
    if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
        Camera.CameraSubject = player.Character.Humanoid
    end
    
    -- Return to original position
    local myHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if myHRP and myOriginalPos then
        myHRP.CFrame = myOriginalPos
        myHRP.AssemblyLinearVelocity = Vector3.zero
    end
    
    controlBtn.Text = "TAKE CONTROL (WALK)"
    controlBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    flyBtn.Text = "FLY THE GUY"
    flyBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 200)
    status.Text = "Stopped & Returned."
end

local function startAction(flyMode)
    if isControlling then
        stopAction()
        return
    end

    if not selectedPlayer or not selectedPlayer.Character then 
        status.Text = "Target invalid or dead." 
        return 
    end
    
    local myChar = player.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myHRP then 
        status.Text = "You are dead." 
        return 
    end

    local plate = nil
    local plates = workspace:FindFirstChild("Plates")
    if plates then
        for _, p in ipairs(plates:GetChildren()) do
            if p:FindFirstChild("Owner") and p.Owner.Value == player then plate = p break end
        end
    end
    
    if not plate then status.Text = "You don't have a plate!" return end
    
    local ap = plate:FindFirstChild("ActiveParts")
    local platePart = plate:FindFirstChild("Plate")
    if not ap or not platePart then status.Text = "Plate missing parts." return end

    targetPlayer = selectedPlayer
    local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    local targetTorso = targetPlayer.Character:FindFirstChild("UpperTorso") or targetPlayer.Character:FindFirstChild("Torso")
    if not targetHRP or not targetTorso then status.Text = "Target missing parts." return end

    status.Text = "Welding..."

    local before = {}
    for _, v in ipairs(ap:GetChildren()) do before[v] = true end
    
    local spawnCF = platePart.CFrame + Vector3.new(0, 15, 0)
    pcall(function() RS.Remotes.StampAsset:InvokeServer(41324919, spawnCF, "{nil}", {targetTorso}, 0) end)

    local block
    for _ = 1, 40 do
        for _, v in ipairs(ap:GetChildren()) do
            if not before[v] then block = v break end
        end
        if block then break end
        task.wait(0.05)
    end

    if not block then status.Text = "Weld failed." return end
    
    myBlock = block:IsA("BasePart") and block or block:FindFirstChildWhichIsA("BasePart")
    if not myBlock then return end

    pcall(function()
        local success, err = pcall(function() myBlock:SetNetworkOwner(player) end)
        if not success then myBlock:SetNetworkOwnershipAuto() end
    end)

    task.wait(0.2)
    
    myOriginalPos = myHRP.CFrame
    targetPos = targetHRP.Position
    targetRot = targetHRP.CFrame - targetHRP.Position
    blockOffset = myBlock.CFrame:ToObjectSpace(targetHRP.CFrame)

    myHRP.CFrame = CFrame.new(targetPos.X, targetPos.Y - 50, targetPos.Z)
    
    myPlatform = Instance.new("Part")
    myPlatform.Size = Vector3.new(10, 1, 10)
    myPlatform.Position = myHRP.Position - Vector3.new(0, 3, 0)
    myPlatform.Anchored = true
    myPlatform.Transparency = 1 
    myPlatform.CanCollide = true
    myPlatform.Parent = workspace

    Camera.CameraSubject = targetPlayer.Character.Humanoid
    Camera.CameraType = Enum.CameraType.Custom
    
    isControlling = true
    isFlying = flyMode
    
    if isFlying then
        controlBtn.Text = "WALKING..."
        controlBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        flyBtn.Text = "STOP FLYING"
        flyBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        status.Text = "Space/Ctrl to Fly Up/Down."
    else
        controlBtn.Text = "STOP CONTROL"
        controlBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        flyBtn.Text = "FLY THE GUY"
        flyBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        status.Text = "WASD to move target."
    end
end

controlBtn.MouseButton1Click:Connect(function() startAction(false) end)
flyBtn.MouseButton1Click:Connect(function() startAction(true) end)

RunService.RenderStepped:Connect(function(dt)
    if not isControlling or not myBlock or not targetPlayer or not targetPlayer.Character then return end
    local myHRP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end

    local camCF = workspace.CurrentCamera.CFrame
    local camLook = camCF.LookVector
    local camRight = camCF.RightVector
    
    local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
    local flatRight = Vector3.new(camRight.X, 0, camRight.Z)
    
    if flatLook.Magnitude < 0.01 then flatLook = Vector3.new(0, 0, -1) else flatLook = flatLook.Unit end
    if flatRight.Magnitude < 0.01 then flatRight = Vector3.new(1, 0, 0) else flatRight = flatRight.Unit end

    local s = tonumber(speedBox.Text)
    if s and s > 0 then CustomSpeed = s end

    local ss = tonumber(snapBox.Text)
    if ss and ss > 0 then SnapSpeed = ss end

    local moveDir = Vector3.zero
    
    -- Horizontal movement for both Walk and Fly
    if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + flatLook end
    if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - flatLook end
    if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + flatRight end
    if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - flatRight end
    
    -- Vertical float for Fly mode
    if isFlying then
        if UIS:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0, 1, 0) end
    end

    if moveDir.Magnitude > 0 then
        moveDir = moveDir.Unit
        targetPos = targetPos + moveDir * CustomSpeed * dt
    end
    
    -- Always rotate to face the flat camera look direction to prevent camera glitching
    local goalRot = CFrame.lookAt(Vector3.zero, flatLook)
    local alpha = math.clamp(SnapSpeed * dt, 0, 1)
    targetRot = targetRot:Lerp(goalRot, alpha)
    
    local victimCF = CFrame.new(targetPos) * targetRot
    local goalBlockCF = victimCF * blockOffset:Inverse()
    
    myBlock.CFrame = myBlock.CFrame:Lerp(goalBlockCF, 0.8)
    
    -- Keep your hidden character level and 50 studs below
    myHRP.CFrame = CFrame.new(targetPos.X, targetPos.Y - 50, targetPos.Z)
    
    if myPlatform then
        myPlatform.Position = Vector3.new(targetPos.X, targetPos.Y - 53, targetPos.Z)
    end
end)