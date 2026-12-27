-- OKAY LIMB REANIMATE v4 (R6): doc thang tu the script ghi vao khop rig
-- Cach lam theo tai lieu LimbReanimate (HiddenProto, goc y tuong Uhhhhhh). Code viet rieng, khong fling.
-- Chet 1 lan -> go Animator -> rig gia (ban dieu khien + script chinh chay len no) -> gui tu the sang khop that
-- STOP [K]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.OkayLimbV3 then warn("[LIMB] dang chay roi") return end
if env.__OKAY_SCRIPT_V26_ACTIVE then warn("[LIMB] v26 da chay truoc: vao lai game roi chi chay file nay") return end

local sethidden = sethiddenproperty or set_hidden_property
if not sethidden then warn("[LIMB] khong co sethiddenproperty: chi minh ban thay") end

local old = player.Character or player.CharacterAdded:Wait()
local oldHum = old:FindFirstChildOfClass("Humanoid")
if not oldHum or oldHum.RigType ~= Enum.HumanoidRigType.R6 then warn("[LIMB] chi ho tro R6") return end
env.OkayLimbV3 = true

-- 1) chet va doi respawn
oldHum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
oldHum:ChangeState(Enum.HumanoidStateType.Dead)
local real = player.CharacterAdded:Wait()
local realHum = real:WaitForChild("Humanoid")
local realRoot = real:WaitForChild("HumanoidRootPart")
real:WaitForChild("Torso")

-- 2) go animation cua nhan vat that
local conns = {}
local function strip(obj)
	if obj:IsA("Animator") or (obj:IsA("LocalScript") and obj.Name == "Animate") then
		task.defer(obj.Destroy, obj)
	elseif obj:IsA("LocalScript") then
		obj.Disabled = true
	end
end
for _, obj in real:GetDescendants() do strip(obj) end
table.insert(conns, real.DescendantAdded:Connect(strip))
task.wait(0.6) -- cho do quan ao / phu kien

-- 3) rig gia
real.Archivable = true
local rig = real:Clone()
rig.Name = "OkayRig"
for _, obj in rig:GetDescendants() do
	if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") or obj:IsA("Animator") then
		obj:Destroy()
	elseif obj:IsA("BasePart") or obj:IsA("Decal") then
		obj.Transparency = 1
	end
end
local rigHum = rig:FindFirstChildOfClass("Humanoid")
Instance.new("Animator").Parent = rigHum
rigHum.BreakJointsOnDeath = false
pcall(function() rigHum.RequiresNeck = false end)
rigHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
rig.Parent = workspace
player.Character = rig
workspace.CurrentCamera.CameraSubject = rigHum

-- 4) khop that <- rig gia
local rigMotors = {}
for _, m in rig:GetDescendants() do
	if m:IsA("Motor6D") and m.Part1 then rigMotors[m.Part1.Name] = m end
end
local joints = {}
for _, m in real:GetDescendants() do
	if m:IsA("Motor6D") and m.Part0 and m.Part1 then
		local p0, p1 = rig:FindFirstChild(m.Part0.Name), rig:FindFirstChild(m.Part1.Name)
		if p0 and p1 then table.insert(joints, {m = m, p0 = p0, p1 = p1, rm = rigMotors[m.Part1.Name]}) end
	end
end

local failed = false
local function send()
	for _, j in joints do
		local m = j.m
		if m.Parent and j.p0.Parent and j.p1.Parent then
			-- khop rig con nguyen: lay dung Transform ma animation/emote vua ghi
			-- khop bi tat (ragdoll): lay theo vi tri part
			local rm, rel = j.rm, nil
			if rm and rm.Parent and rm.Enabled then
				rel = rm.C0 * rm.Transform * rm.C1:Inverse()
			else
				rel = j.p0.CFrame:ToObjectSpace(j.p1.CFrame)
			end
			local t = m.C0:Inverse() * rel * m.C1
			m.MaxVelocity = 9e9
			m.Transform = t
			if sethidden and not failed then
				local axis, angle = t:ToAxisAngle()
				local ok, err = pcall(function()
					sethidden(m, "ReplicateCurrentOffset6D", t.Position)
					sethidden(m, "ReplicateCurrentAngle6D", axis * angle)
				end)
				if not ok then failed = true warn("[LIMB] khong gui duoc tu the: " .. tostring(err)) end
			end
		end
	end
end

local rigRoot = rig:FindFirstChild("HumanoidRootPart")
table.insert(conns, RunService.PreSimulation:Connect(function()
	if not (realRoot.Parent and rigRoot.Parent) then return end
	for _, p in real:GetDescendants() do
		if p:IsA("BasePart") then p.CanCollide = false end
	end
	realHum.AutoRotate = false
	realHum:ChangeState(Enum.HumanoidStateType.Freefall)
	realRoot.CFrame = rigRoot.CFrame
	realRoot.AssemblyLinearVelocity = Vector3.zero
	realRoot.AssemblyAngularVelocity = Vector3.zero
	send()
end))
table.insert(conns, RunService.PreRender:Connect(send))

-- 5) tat
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "OkayLimbGui", false
gui.Parent = player:WaitForChild("PlayerGui")
local button = Instance.new("TextButton")
button.Size, button.Position = UDim2.fromOffset(110, 36), UDim2.new(0, 12, 0.5, -18)
button.BackgroundColor3, button.TextColor3 = Color3.fromRGB(140, 48, 70), Color3.new(1, 1, 1)
button.Font, button.TextSize, button.Text, button.Parent = Enum.Font.GothamBold, 13, "STOP  [K]", gui
Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

local function stop()
	if not env.OkayLimbV3 then return end
	env.OkayLimbV3 = nil
	for _, c in conns do c:Disconnect() end
	gui:Destroy()
	if real.Parent then
		player.Character = real
		realHum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
		realHum:ChangeState(Enum.HumanoidStateType.Dead)
	end
	task.delay(1, function() rig:Destroy() end)
end
button.Activated:Connect(stop)
table.insert(conns, UIS.InputBegan:Connect(function(i, typing)
	if not typing and i.KeyCode == Enum.KeyCode.K then stop() end
end))
table.insert(conns, rigHum.Died:Connect(stop))
table.insert(conns, player.CharacterAdded:Connect(function(c)
	if c ~= rig and c ~= real then stop() end
end))

-- 6) script chinh chay len rig
task.wait(0.3)
loadstring(game:HttpGet("https://raw.githubusercontent.com/nnn909019-lang/okay-hub/main/okay_script_v26.lua"))()

-- kiem tra: script chinh co dang ghi animation len rig khong
task.delay(6, function()
	if not env.OkayLimbV3 then return end
	local moving = 0
	for _, j in joints do
		if j.rm and j.rm.Transform ~= CFrame.identity then moving += 1 end
	end
	print("[LIMB] khop rig co animation:", moving, "/", #joints,
		"| script chinh:", env.__OKAY_SCRIPT_V26_ACTIVE == true,
		"| nhan vat dang dung:", player.Character and player.Character.Name)
end)
