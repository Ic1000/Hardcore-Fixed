-- ========================================================
--   FROSTBITE ENTITY SCRIPT (BALANCED BLUE ROOM & FULL FACE)
-- ========================================================

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local gameData = ReplicatedStorage:WaitForChild("GameData", 10)
local latestRoom = gameData and gameData:WaitForChild("LatestRoom", 10)
if latestRoom then
	latestRoom.Changed:Wait()
end

local plr = Players.LocalPlayer

local function GetRoom()
	local currentRooms = workspace:WaitForChild("CurrentRooms", 10)
	local latestRoomValue = latestRoom and latestRoom.Value
	if currentRooms and latestRoomValue then
		return currentRooms:FindFirstChild(tostring(latestRoomValue))
	end
	return nil
end

local currentRoom = GetRoom()
if not currentRoom then
	warn("Không tìm thấy phòng hiện tại!")
	return
end

local success, objects = pcall(function()
	return game:GetObjects("rbxassetid://12272255258")
end)

if not success or not objects or #objects == 0 then
	warn("Không thể tải Asset Frostbite!")
	return
end

local s = objects[1]
s.Name = "Frostbite"
s.Parent = workspace

local entity = s:FindFirstChildWhichIsA("BasePart") or s:FindFirstChild("Part") or s
if not entity then
	warn("Không tìm thấy BasePart trong Entity!")
	s:Destroy()
	return
end

if not s.PrimaryPart then
	s.PrimaryPart = entity
end

-- ========================================================
-- ĐỊNH VỊ VỊ TRÍ CHUẨN XÁC TRÊN MẶT SÀN
-- ========================================================

local function SetEntityPositionOnFloor(targetRoom)
	local floorPart = targetRoom:FindFirstChild("Parts") and targetRoom.Parts:FindFirstChild("Floor")
	local baseCFrame = floorPart and floorPart.CFrame or targetRoom:GetPivot()

	local rayOrigin = baseCFrame.Position + Vector3.new(0, 15, 0)
	local rayDirection = Vector3.new(0, -50, 0)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local excludeList = { s }
	if plr.Character then
		table.insert(excludeList, plr.Character)
	end
	raycastParams.FilterDescendantsInstances = excludeList

	local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)

	local targetPosition
	if raycastResult then
		targetPosition = raycastResult.Position + Vector3.new(0, -2, 0)
	else
		targetPosition = baseCFrame.Position + Vector3.new(0, -3, 0)
	end

	local finalCFrame = CFrame.new(targetPosition)

	if s:IsA("Model") then
		s:PivotTo(finalCFrame)
	elseif entity:IsA("BasePart") then
		entity.CFrame = finalCFrame
	end
end

SetEntityPositionOnFloor(currentRoom)

if entity:FindFirstChild("Part") then
	entity.Part.CFrame = entity.CFrame
end

local camera = workspace.CurrentCamera
local cameraShaker
local okShaker, CameraShaker = pcall(function()
	return require(ReplicatedStorage:WaitForChild("CameraShaker", 5))
end)
if okShaker and CameraShaker and camera then
	pcall(function()
		cameraShaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCF)
			camera.CFrame = camera.CFrame * shakeCF
		end)
		cameraShaker:Start()
	end)
end

-- ========================================================
-- HIỆU ỨNG PHÒNG XANH DỄ NHÌN & ÂM THANH KHỞI ĐẦU
-- ========================================================

pcall(function()
	if entity:FindFirstChild("Ambience") then entity.Ambience:Stop() end
	if entity:FindFirstChild("AmbienceFar") then entity.AmbienceFar:Stop() end
end)

local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://137044859218769"
sound.Looped = false
sound.Volume = 2
sound.Parent = entity
pcall(function()
	sound:Play()
end)

local oldCC = Lighting:FindFirstChild("Frostbite_ColorCorrection")
if oldCC then
	oldCC:Destroy()
end

local freezeCC = Instance.new("ColorCorrectionEffect")
freezeCC.Name = "Frostbite_ColorCorrection"
freezeCC.TintColor = Color3.new(1, 1, 1)
freezeCC.Enabled = false
freezeCC.Parent = Lighting

-- Tạm ẩn các hiệu ứng khuôn mặt và khói ban đầu
local attachment = entity:FindFirstChild("Attachment") or s:FindFirstChild("Attachment", true)
if attachment then
	for _, name in ipairs({ "face", "BlackTrail", "Heylois" }) do
		local obj = attachment:FindFirstChild(name)
		if obj and (obj:IsA("ParticleEmitter") or obj:IsA("BillboardGui")) then
			obj.Enabled = false
		end
	end
	for _, name in ipairs({ "smoke", "BlackTrai3l", "BlackTrai2l" }) do
		local obj = attachment:FindFirstChild(name)
		if obj and (obj:IsA("ParticleEmitter") or obj:IsA("BillboardGui")) then
			obj.Enabled = true
		end
	end
end

local introShake
if cameraShaker then
	pcall(function()
		introShake = cameraShaker:StartShake(3.6, 55, 5)
	end)
end

local freezeShake

-- ========================================================
-- SAU 8 GIÂY: KÍCH HOẠT FULL FACE, KHÓI VÀ HIỆU ỨNG GƯƠNG MẶT
-- ========================================================

task.wait(8)

if not s or not s.Parent then
	return
end

if introShake then
	pcall(function()
		introShake:StartFadeOut(2.5)
	end)
end

if cameraShaker then
	pcall(function()
		freezeShake = cameraShaker:StartShake(2, 55, 25, nil, Vector3.new(5, 5, 5))
	end)
end

freezeCC.Enabled = true
TweenService:Create(freezeCC, TweenInfo.new(7), {
	TintColor = Color3.new(0.00784314, 0.188235, 1),
}):Play()

if attachment then
	for _, v in ipairs({ "face", "Heylois", "BlackTrail", "BlackTrai2l", "BlackTrai3l", "smoke" }) do
		local child = attachment:FindFirstChild(v)
		if child then
			if child:IsA("ParticleEmitter") then
				child.Enabled = true
				child.Rate = 500
			elseif child:IsA("Decal") or child:IsA("Texture") then
				child.Transparency = 0
			elseif child:IsA("BillboardGui") then
				child.Enabled = true
			end
		end
	end
end

pcall(function()
	local frostbiteModel = s:FindFirstChild("Frostbite") or s
	if frostbiteModel then
		local frostyNew = frostbiteModel:FindFirstChild("FrostyNew") or frostbiteModel
		if frostyNew then
			local frostPart = frostyNew:FindFirstChild("part") or frostyNew
			for _, particle in ipairs(frostPart:GetDescendants()) do
				if particle:IsA("ParticleEmitter") then
					particle.Enabled = true
					particle.Rate = 500
				end
			end
		end
	end
end)

pcall(function()
	if entity:FindFirstChild("Ambience") then
		entity.Ambience.SoundId = "rbxassetid://1102548016"
		entity.Ambience.Volume = 0.2
		entity.Ambience:Play()
	end
	if entity:FindFirstChild("AmbienceFar") then
		entity.AmbienceFar.Volume = 0.1
		entity.AmbienceFar:Play()
	end
end)

local activeSound = Instance.new("Sound")
activeSound.Name = "Frostbite_ActiveSound"
activeSound.SoundId = "rbxassetid://127072724991408"
activeSound.Volume = 1.5
activeSound.Looped = true
activeSound.Parent = entity
pcall(function()
	activeSound:Play()
end)

local function IsLighterActive(character)
	if not character then return false end
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") then
			local name = child.Name:lower()
			if name:find("lighter") or name:find("seek") or name:find("match") or name:find("torch") then
				if child:GetAttribute("IsOn") == true or child:GetAttribute("Lit") == true or child:GetAttribute("Enabled") == true or child:GetAttribute("Active") == true then
					return true
				end
				for _, flame in ipairs(child:GetDescendants()) do
					if (flame:IsA("ParticleEmitter") or flame:IsA("Light")) and flame.Enabled then
						return true
					end
				end
			end
		end
	end
	return false
end

local active = true
local diedConn

local function setupCharacter(char)
	if not char then return end
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end

	if diedConn then diedConn:Disconnect() end
	diedConn = hum.Died:Connect(function()
		active = false
	end)
end

if plr.Character then
	setupCharacter(plr.Character)
end
plr.CharacterAdded:Connect(setupCharacter)

task.spawn(function()
	while active and s and s.Parent do
		task.wait(1)
		if not active or not s or not s.Parent then
			break
		end
		local chr = plr.Character
		if chr then
			local hum = chr:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local isProtected = IsLighterActive(chr)
				if not isProtected then
					hum:TakeDamage(5)
					pcall(function()
						local stats = ReplicatedStorage:FindFirstChild("GameStats")
						local playerStat = stats and stats:FindFirstChild("Player_" .. plr.Name)
						if playerStat and playerStat:FindFirstChild("Total") and playerStat.Total:FindFirstChild("DeathCause") then
							playerStat.Total.DeathCause.Value = "Frostbite"
						end
					end)
				end
			else
				active = false
			end
		else
			active = false
		end
	end
end)

local cleanedUp = false
local function Cleanup()
	if cleanedUp then return end
	cleanedUp = true
	active = false

	if freezeShake then
		pcall(function()
			freezeShake:StartFadeOut(15)
		end)
	end
	if introShake then
		pcall(function()
			introShake:StartFadeOut(1)
		end)
	end

	if diedConn then
		diedConn:Disconnect()
		diedConn = nil
	end

	local des
	pcall(function()
		if entity and entity.Parent then
			if entity:FindFirstChild("Ambience") then entity.Ambience:Stop() end
			if entity:FindFirstChild("AmbienceFar") then entity.AmbienceFar:Stop() end
			if entity:FindFirstChild("Frostbite_ActiveSound") then entity.Frostbite_ActiveSound:Stop() end
		end

		des = Instance.new("Sound")
		des.SoundId = "rbxassetid://111715441853991"
		des.Looped = false
		des.Volume = 1.5
		des.Parent = workspace
		des:Play()

		Debris:AddItem(des, 6)
	end)

	pcall(function()
		if attachment then
			for _, v in ipairs({ "face", "Heylois", "BlackTrail" }) do
				local child = attachment:FindFirstChild(v)
				if child and (child:IsA("ParticleEmitter") or child:IsA("BillboardGui")) then
					child.Enabled = false
				end
			end
		end
	end)

	pcall(function()
		local frostPart = entity:FindFirstChild("Part") or entity:FindFirstChild("part")
		if frostPart then
			for _, particle in ipairs(frostPart:GetDescendants()) do
				if particle:IsA("ParticleEmitter") then
					particle.Enabled = false
				end
			end
		end
	end)

	if des and des.Parent then
		if des.IsLoaded and des.TimeLength > 0 then
			task.wait(math.min(des.TimeLength, 4))
		else
			task.wait(3)
		end
	else
		task.wait(3)
	end

	if attachment then
		for _, v in ipairs({ "face", "Heylois", "BlackTrail", "BlackTrai2l", "BlackTrai3l", "smoke" }) do
			local child = attachment:FindFirstChild(v)
			if child and (child:IsA("ParticleEmitter") or child:IsA("BillboardGui")) then
				child.Enabled = false
			end
		end
	end

	task.wait(2)

	pcall(function()
		if s and s.Parent then s:Destroy() end
	end)

	if freezeCC and freezeCC.Parent then
		local tweenOut = TweenService:Create(freezeCC, TweenInfo.new(3), {
			TintColor = Color3.fromRGB(255, 255, 255),
			Saturation = 0,
			Contrast = 0,
		})
		tweenOut:Play()
		tweenOut.Completed:Once(function()
			if freezeCC and freezeCC.Parent then
				freezeCC:Destroy()
			end
		end)
	end
end

local latestRoomVal = ReplicatedStorage:WaitForChild("GameData"):WaitForChild("LatestRoom", 10)
local roomConnection
if latestRoomVal then
	roomConnection = latestRoomVal.Changed:Connect(function()
		if roomConnection then
			roomConnection:Disconnect()
			roomConnection = nil
		end
		Cleanup()
	end)
end

if plr.Character then
	local hum = plr.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Died:Connect(function()
			if roomConnection then
				roomConnection:Disconnect()
				roomConnection = nil
			end
			Cleanup()
		end)
	end
end
