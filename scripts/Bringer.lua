--== Bring / Teleport + Mass Move — Test Dev GUI (v9.1) ==--
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Remotes = RS:WaitForChild("Remotes")
local StampAsset  = Remotes:WaitForChild("StampAsset")
local DeleteAsset = Remotes:WaitForChild("DeleteAsset")
local LP = Players.LocalPlayer

local ASSET_ID = 41324919
local STAMP_UUID = "{nil}"
local UBER_VIP_COORDS = Vector3.new(-82, 17633, 8988)

--== helpers ==--
local function getMyPlate()
    local plates = workspace:FindFirstChild("Plates")
    if not plates then return nil end
    for _, plate in ipairs(plates:GetChildren()) do
        local owner = plate:FindFirstChild("Owner")
        if owner and owner.Value == LP then return plate end
    end
    return nil
end

local function getPlatePart(plate)
    if not plate then return nil end
    return plate:FindFirstChild("Plate") or plate:FindFirstChildWhichIsA("BasePart")
end

local function getTorso(p)
    local c = p.Character
    if not c then return nil end
    return c:FindFirstChild("Torso")
        or c:FindFirstChild("UpperTorso")
        or c:FindFirstChild("HumanoidRootPart")
end

local function isSitting(p)
    local c = p.Character
    if not c then return false end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if hum and hum.Sit then return true end
    local hrp = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
    if hrp and hrp:FindFirstChild("SeatWeld") then return true end
    return false
end

--== GUI ==--
local Sg = Instance.new("ScreenGui")
Sg.Name = "BringToMeDev"
Sg.Parent = CoreGui
Sg.ResetOnSpawn = false
Sg.IgnoreGuiInset = true

local MF = Instance.new("Frame", Sg)
MF.Size = UDim2.new(0, 340, 0, 650)
MF.Position = UDim2.new(0.5, -170, 0.5, -325)
MF.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MF.BorderSizePixel = 0
MF.Active = true
Instance.new("UICorner", MF).CornerRadius = UDim.new(0, 8)

local MS = Instance.new("UIStroke", MF)
MS.Color = Color3.fromRGB(130, 80, 255)
MS.Thickness = 1.5
MS.Transparency = 0.5

local Title = Instance.new("TextLabel", MF)
Title.Size = UDim2.new(1, 0, 0, 32)
Title.BackgroundTransparency = 1
Title.Text = "Bring / Teleport — Guaranteed"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14

local drag, dStart, sPos = false, nil, nil
Title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag, dStart, sPos = true, i.Position, MF.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then drag = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dStart
        MF.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
    end
end)

local Status = Instance.new("TextLabel", MF)
Status.Size = UDim2.new(1, -20, 0, 60)
Status.Position = UDim2.new(0, 10, 0, 575)
Status.BackgroundTransparency = 1
Status.Text = "loading…"
Status.TextColor3 = Color3.fromRGB(150, 150, 150)
Status.Font = Enum.Font.Gotham
Status.TextSize = 11
Status.TextWrapped = true
Status.TextYAlignment = Enum.TextYAlignment.Top
Status.TextXAlignment = Enum.TextXAlignment.Left

local function setStatus(s)
    Status.Text = s
    print("[bring] " .. s)
end

--== player list ==--
local ListFrame = Instance.new("ScrollingFrame", MF)
ListFrame.Size = UDim2.new(1, -20, 0, 180)
ListFrame.Position = UDim2.new(0, 10, 0, 40)
ListFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
ListFrame.BorderSizePixel = 0
ListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ListFrame.ScrollBarThickness = 4
ListFrame.ScrollBarImageColor3 = Color3.fromRGB(130, 80, 255)
Instance.new("UICorner", ListFrame).CornerRadius = UDim.new(0, 6)

local ListLayout = Instance.new("UIListLayout", ListFrame)
ListLayout.Padding = UDim.new(0, 4)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ListFrame.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 8)
end)

local selectedTarget = nil
local selectedDestPlayer = nil
local rows = {}
local rowPlayers = {}

local function refreshRow(row)
    local p = rowPlayers[row]
    if not p or not p.Parent then return end
    local isMe = (p == LP)
    local sitting = isSitting(p)

    if p == selectedTarget then
        row.BackgroundColor3 = Color3.fromRGB(70, 40, 130)
        row.TextColor3 = Color3.fromRGB(255, 255, 255)
    elseif p == selectedDestPlayer then
        row.BackgroundColor3 = Color3.fromRGB(200, 120, 40)
        row.TextColor3 = Color3.fromRGB(255, 255, 255)
    elseif sitting then
        row.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
        row.TextColor3 = Color3.fromRGB(130, 130, 140)
    else
        row.BackgroundColor3 = isMe and Color3.fromRGB(40, 40, 70) or Color3.fromRGB(35, 35, 42)
        row.TextColor3 = isMe and Color3.fromRGB(160, 140, 255) or Color3.fromRGB(220, 220, 225)
    end

    row.Text = "  " .. p.Name .. (sitting and "   [sitting]" or "")
end

local function makeRow(p)
    local Row = Instance.new("TextButton", ListFrame)
    Row.Size = UDim2.new(1, -8, 0, 26)
    Row.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    Row.BorderSizePixel = 0
    Row.Text = "  " .. p.Name
    Row.TextColor3 = Color3.fromRGB(220, 220, 225)
    Row.Font = Enum.Font.Gotham
    Row.TextSize = 12
    Row.TextXAlignment = Enum.TextXAlignment.Left
    Row.AutoButtonColor = false
    Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 4)

    rowPlayers[Row] = p

    Row.MouseButton1Click:Connect(function()
        selectedTarget = (selectedTarget == p) and nil or p
        if selectedTarget then setStatus("target: " .. selectedTarget.Name) else setStatus("target cleared") end
        for _, r in ipairs(rows) do refreshRow(r) end
    end)
    Row.MouseButton2Click:Connect(function()
        selectedDestPlayer = (selectedDestPlayer == p) and nil or p
        if selectedDestPlayer then setStatus("dest player: " .. selectedDestPlayer.Name) else setStatus("dest player cleared") end
        for _, r in ipairs(rows) do refreshRow(r) end
    end)

    return Row
end

local function rebuildList()
    for _, r in ipairs(rows) do r:Destroy() end
    rows = {}
    rowPlayers = {}
    selectedTarget = nil
    selectedDestPlayer = nil
    local players = Players:GetPlayers()
    table.sort(players, function(a, b) return a.Name:lower() < b.Name:lower() end)
    for i, p in ipairs(players) do
        local r = makeRow(p)
        r.LayoutOrder = i
        table.insert(rows, r)
        refreshRow(r)
    end
end

rebuildList()
Players.PlayerAdded:Connect(function() task.wait(0.1) rebuildList() end)
Players.PlayerRemoving:Connect(function() task.wait(0.1) rebuildList() end)

task.spawn(function()
    while Sg.Parent do
        for _, r in ipairs(rows) do if r.Parent then refreshRow(r) end end
        task.wait(0.5)
    end
end)

--== destination mode ==--
local DestMode = "ME"

local DestLabel = Instance.new("TextLabel", MF)
DestLabel.Size = UDim2.new(1, -20, 0, 18)
DestLabel.Position = UDim2.new(0, 10, 0, 225)
DestLabel.BackgroundTransparency = 1
DestLabel.Text = "DESTINATION MODE   (left = target · right = dest player)"
DestLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
DestLabel.Font = Enum.Font.GothamBold
DestLabel.TextSize = 10
DestLabel.TextXAlignment = Enum.TextXAlignment.Left

local CoordsFrame = Instance.new("Frame", MF)
CoordsFrame.Size = UDim2.new(1, -20, 0, 30)
CoordsFrame.Position = UDim2.new(0, 10, 0, 278)
CoordsFrame.BackgroundTransparency = 1
CoordsFrame.Visible = false

local function makeBox(placeholder, default, x, w)
    local B = Instance.new("TextBox", CoordsFrame)
    B.Size = UDim2.new(0, w, 0, 28)
    B.Position = UDim2.new(0, x, 0, 0)
    B.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    B.PlaceholderText = placeholder
    B.Text = default
    B.TextColor3 = Color3.fromRGB(255, 255, 255)
    B.Font = Enum.Font.Gotham
    B.TextSize = 11
    B.BorderSizePixel = 0
    B.ClearTextOnFocus = false
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 4)
    return B
end

local XBox = makeBox("X", "0", 0, 95)
local YBox = makeBox("Y", "0", 100, 95)
local ZBox = makeBox("Z", "0", 200, 95)

local function setMode(mode)
    DestMode = mode
    for _, c in ipairs(MF:GetChildren()) do
        if c:IsA("TextButton") and c:GetAttribute("DestMode") then
            local active = (c:GetAttribute("DestMode") == DestMode)
            c.BackgroundColor3 = active and Color3.fromRGB(70, 40, 170) or Color3.fromRGB(35, 35, 42)
            c.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 210)
        end
    end
    CoordsFrame.Visible = (DestMode == "COORDS")
    setStatus("destination mode: " .. DestMode)
end

local function makeModeBtn(text, x, w, mode)
    local B = Instance.new("TextButton", MF)
    B.Size = UDim2.new(0, w, 0, 26)
    B.Position = UDim2.new(0, x, 0, 246)
    B.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    B.Text = text
    B.TextColor3 = Color3.fromRGB(200, 200, 210)
    B.Font = Enum.Font.GothamBold
    B.TextSize = 11
    B.BorderSizePixel = 0
    B:SetAttribute("DestMode", mode)
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 4)
    B.MouseButton1Click:Connect(function() setMode(mode) end)
    return B
end

local ModeMeBtn     = makeModeBtn("TO ME",     10,  100, "ME")
local ModePlayerBtn = makeModeBtn("TO PLAYER", 116, 100, "PLAYER")
local ModeCoordsBtn = makeModeBtn("TO COORDS", 222, 108, "COORDS")

setMode("ME")

--== action buttons ==--
local function createBtn(text, yPos, color)
    local B = Instance.new("TextButton", MF)
    B.Size = UDim2.new(1, -20, 0, 32)
    B.Position = UDim2.new(0, 10, 0, yPos)
    B.BackgroundColor3 = color
    B.Text = text
    B.TextColor3 = Color3.fromRGB(255, 255, 255)
    B.Font = Enum.Font.GothamBold
    B.TextSize = 12
    B.BorderSizePixel = 0
    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 6)
    return B
end

local MoveBtn       = createBtn("MOVE SELECTED TO DESTINATION MODE", 315, Color3.fromRGB(70, 40, 170))
local MoveAllBtn    = createBtn("MOVE ALL TO DESTINATION MODE", 352, Color3.fromRGB(90, 60, 200))
local MoveVipBtn    = createBtn("MOVE SELECTED TO UBER VIP", 389, Color3.fromRGB(180, 40, 180))

local ToCoordsBtn   = createBtn("MOVE ALL TO COORDS", 426, Color3.fromRGB(70, 150, 70))
local ToPlayerBtn   = createBtn("MOVE ALL TO PLAYER", 463, Color3.fromRGB(200, 120, 40))
local ToVipBtn      = createBtn("MOVE ALL TO UBER VIP", 500, Color3.fromRGB(200, 50, 50))

--== core ==--
local function resolveDestination()
    if DestMode == "ME" then
        local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not myHRP then return nil, "no HRP" end
        return myHRP.Position
    elseif DestMode == "PLAYER" then
        if not selectedDestPlayer then return nil, "no dest player selected (right-click one)" end
        local t = getTorso(selectedDestPlayer)
        if not t then return nil, "dest player has no torso" end
        return t.Position
    elseif DestMode == "COORDS" then
        return Vector3.new(
            tonumber(XBox.Text) or 0,
            tonumber(YBox.Text) or 0,
            tonumber(ZBox.Text) or 0
        )
    end
    return nil, "unknown mode"
end

local function moveTarget(target, destPos, quiet)
    if isSitting(target) then
        if not quiet then setStatus(target.Name .. " is sitting — skipped") end
        return false
    end

    local torso = getTorso(target)
    if not torso then
        if not quiet then setStatus("target has no torso") end
        return false
    end

    local plate = getMyPlate()
    local platePart = getPlatePart(plate)
    if not plate or not platePart then
        if not quiet then setStatus("no plate for you — stand on your plate") end
        return false
    end

    local them = torso.Position
    local delta = destPos - them
    local stampPos = platePart.Position + Vector3.new(0, 15, 0)

    if not quiet then
        setStatus(("target=%s delta=(%.1f,%.1f,%.1f)"):format(
            target.Name, delta.X, delta.Y, delta.Z
        ))
    end

    local beforeWelds = {}
    for _, w in ipairs(torso:GetChildren()) do
        if w:IsA("WeldConstraint") then beforeWelds[w] = true end
    end

    local ok, err = pcall(function()
        StampAsset:InvokeServer(ASSET_ID, CFrame.new(stampPos), STAMP_UUID, {torso}, 0)
    end)
    if not ok then
        if not quiet then setStatus("stamp err: " .. tostring(err)) end
        return false
    end

    local block
    local tries = 0
    repeat
        for _, w in ipairs(torso:GetChildren()) do
            if w:IsA("WeldConstraint") and not beforeWelds[w] then
                if w.Part1 and w.Part1.Parent and w.Part1 ~= torso then
                    block = w.Part1
                    break
                elseif w.Part0 and w.Part0.Parent and w.Part0 ~= torso then
                    block = w.Part0
                    break
                end
            end
        end
        if not block then
            RunService.Heartbeat:Wait()
            tries = tries + 1
        end
    until block or tries > 120

    if not block then
        if not quiet then setStatus("weld failed for " .. target.Name) end
        return false
    end

    task.wait(0.15)

    local originals = {}
    local modelToDelete = block:FindFirstAncestorWhichIsA("Model") or block
    
    if block:IsA("BasePart") then
        originals[block] = block.CFrame
        block.CanCollide = false
    end
    for _, d in ipairs(modelToDelete:GetDescendants()) do
        if d:IsA("BasePart") then
            originals[d] = d.CFrame
            d.CanCollide = false
        end
    end

    for i = 1, 6 do
        for part, cf in pairs(originals) do
            if part.Parent then
                part.CFrame = cf + delta
                part.AssemblyLinearVelocity = Vector3.zero
            end
        end
        RunService.Stepped:Wait()
    end

    task.wait(0.1)
    pcall(function() DeleteAsset:InvokeServer(modelToDelete) end)
    
    if not quiet then
        setStatus("done: " .. target.Name)
    end
    return true
end

local function moveAllTo(destPos, label)
    local moved, skipped = 0, 0
    setStatus("launching all to " .. label .. "…")
    
    for _, p in ipairs(Players:GetPlayers()) do
        -- THIS is what prevents you from being affected by "Move All"
        if p ~= LP then 
            if isSitting(p) then
                skipped = skipped + 1
            else
                moved = moved + 1
                task.spawn(moveTarget, p, destPos, true)
                task.wait(0.03) 
            end
        end
    end
    setStatus(("launched %d targets · skipped %d"):format(moved, skipped))
end

--== binds ==--
MoveBtn.MouseButton1Click:Connect(function()
    if not selectedTarget then setStatus("no target selected") return end
    local destPos, err = resolveDestination()
    if not destPos then setStatus("dest error: " .. tostring(err)) return end
    setStatus("moving " .. selectedTarget.Name .. " → " .. DestMode)
    moveTarget(selectedTarget, destPos, false)
end)

MoveVipBtn.MouseButton1Click:Connect(function()
    if not selectedTarget then setStatus("no target selected") return end
    setStatus("moving " .. selectedTarget.Name .. " → UBER VIP")
    moveTarget(selectedTarget, UBER_VIP_COORDS, false)
end)

MoveAllBtn.MouseButton1Click:Connect(function()
    local destPos, err = resolveDestination()
    if not destPos then setStatus("dest error: " .. tostring(err)) return end
    moveAllTo(destPos, DestMode)
end)

ToCoordsBtn.MouseButton1Click:Connect(function()
    local dest = Vector3.new(
        tonumber(XBox.Text) or 0,
        tonumber(YBox.Text) or 0,
        tonumber(ZBox.Text) or 0
    )
    moveAllTo(dest, "COORDS")
end)

ToPlayerBtn.MouseButton1Click:Connect(function()
    if not selectedDestPlayer then setStatus("no dest player selected") return end
    local torso = getTorso(selectedDestPlayer)
    if not torso then setStatus("dest player has no torso") return end
    moveAllTo(torso.Position, selectedDestPlayer.Name)
end)

ToVipBtn.MouseButton1Click:Connect(function()
    moveAllTo(UBER_VIP_COORDS, "UBER VIP")
end)

--== startup ==--
task.spawn(function()
    local plate = getMyPlate()
    if not plate then
        setStatus("no plate for you — stand on your plate")
    else
        setStatus("ready. VIP coords: -82, 17633, 8988")
    end
end)
