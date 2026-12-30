-- Okay Reanimate | Dual Clone + Gelatek PD Godmode
-- Chi clone (PhysicalShell + Controller) | God = Gelatek PermanentDeath
-- Cam follow Head | STOP [K]

local camFollowHead = true
local R15toR6 = true
local novoid = true
local hideHealth = true -- an thanh mau (chi tren man hinh cua minh)

local lp = game:GetService("Players").LocalPlayer
local rs = game:GetService("RunService")
local ws = game:GetService("Workspace")
local sg = game:GetService("StarterGui")
local uis = game:GetService("UserInputService")
local Players = game:GetService("Players")

local stepped, heartbeat, renderstepped = rs.Stepped, rs.Heartbeat, rs.RenderStepped
local twait, tdelay = task.wait, task.delay
local cf, v3, angles, rad, inf = CFrame.new, Vector3.new, CFrame.Angles, math.rad, math.huge
local v3_0, cf_0 = v3(0,0,0), cf(0,0,0)
local v3_xz, v3_net = v3(8,0,8), v3(0.1,25.1,0.1)

local hasReplicate = type(replicatesignal) == "function"
local loops = {} -- moi ket noi chay lien tuc, STOP se ngat het
local function keep(conn) table.insert(loops, conn) return conn end
local model -- khai bao som: code cam sung o duoi can thay bien nay
local okayStopping = false

local function getNetlessVelocity(vel)
	if vel.Magnitude < 0.1 then return v3_net end
	return vel * v3_xz + v3_net
end

local function gp(parent, name, className)
	if typeof(parent) ~= "Instance" then return nil end
	for _, v in pairs(parent:GetChildren()) do
		if v.Name == name and v:IsA(className) then return v end
	end
	return nil
end

local c = lp.Character
if not (c and c.Parent) then return end
c:GetPropertyChangedSignal("Parent"):Connect(function()
	if not (c and c.Parent) then c = nil end
end)

local function isHoldingTool()
	return c and c:FindFirstChildOfClass("Tool") ~= nil
end

-- AK / gun anim: tool + RightGrip tren CONTROLLER
-- Anim quay tay + sung tren FakeRig; physical arm chi CFrame theo (align)
-- KHONG pha weld BEN TRONG sung (Receiver/Magazine...); chi pha weld noi physical body

local function getControllerArm(side)
	local names = side == "Left"
		and { "Left Arm", "LeftHand", "LeftUpperArm" }
		or { "Right Arm", "RightHand", "RightUpperArm" }
	for _, name in ipairs(names) do
		for _, v in pairs(c:GetChildren()) do
			if v:IsA("BasePart") and v.Name == name and (not model or not v:IsDescendantOf(model)) then
				return v
			end
		end
	end
	return nil
end

local function isGunTool(tool)
	if not tool then return false end
	local n = string.lower(tool.Name)
	if n:find("ak") or n:find("gun") or n:find("rifle") or n:find("pistol")
		or n:find("weapon") or n:find("m4") or n:find("ar15") then
		return true
	end
	-- co Handle + nhieu part = kha nang la sung
	local parts = 0
	for _, v in pairs(tool:GetDescendants()) do
		if v:IsA("BasePart") then parts += 1 end
	end
	return parts >= 2
end

local function stripToolWeldsToPhysical(tool)
	if not (tool and model) then return end
	-- chi pha joint noi tool <-> PhysicalShell (giu nguyen joint trong sung)
	for _, j in pairs(tool:GetDescendants()) do
		if j:IsA("Weld") or j:IsA("WeldConstraint") or j:IsA("Motor6D") or j:IsA("ManualWeld") then
			local p0, p1 = j.Part0, j.Part1
			local a = p0 and p0:IsDescendantOf(model)
			local b = p1 and p1:IsDescendantOf(model)
			if a or b then
				pcall(function() j:Destroy() end)
			end
		end
	end
	for _, j in pairs(c:GetDescendants()) do
		if j:IsA("Weld") or j:IsA("WeldConstraint") or j:IsA("Motor6D") then
			local p0, p1 = j.Part0, j.Part1
			if not (p0 and p1) then continue end
			local inTool = p0:IsDescendantOf(tool) or p1:IsDescendantOf(tool) or p0.Name == "Handle" or p1.Name == "Handle"
			local inPhys = p0:IsDescendantOf(model) or p1:IsDescendantOf(model)
			if inTool and inPhys then
				pcall(function() j:Destroy() end)
			end
		end
	end
	-- xoa grip tren physical (anim hay dat nham)
	for _, j in pairs(model:GetDescendants()) do
		if j:IsA("Motor6D") and (j.Name == "RightGrip" or j.Name == "LeftGrip") then
			pcall(function() j:Destroy() end)
		end
	end
end

local function ensureGunOnController(tool)
	if not tool then return end
	if model and tool:IsDescendantOf(model) then
		tool.Parent = c
	elseif tool.Parent ~= c then
		local bp = lp:FindFirstChildOfClass("Backpack")
		if tool.Parent ~= bp then
			pcall(function() tool.Parent = c end)
		end
	end

	stripToolWeldsToPhysical(tool)

	local handle = tool:FindFirstChild("Handle")
	if not (handle and handle:IsA("BasePart")) then return end

	local arm = getControllerArm("Right")
	if not arm then return end

	-- Tim RightGrip hien co (anim AK thuong tu tao / chinh C0)
	local grip = arm:FindFirstChild("RightGrip")
	if not (grip and grip:IsA("Motor6D")) then
		for _, j in pairs(c:GetDescendants()) do
			if j:IsA("Motor6D") and j.Name == "RightGrip" and (not model or not j:IsDescendantOf(model)) then
				grip = j
				break
			end
		end
	end

	if grip and grip:IsA("Motor6D") then
		-- chi sua Part0/Part1 neu lech — GIU C0/C1 de anim sung van dung
		if grip.Part0 ~= arm or grip.Part1 ~= handle then
			grip.Part0 = arm
			grip.Part1 = handle
		end
		if grip.Parent ~= arm then
			grip.Parent = arm
		end
	else
		local m = Instance.new("Motor6D")
		m.Name = "RightGrip"
		m.Part0 = arm
		m.Part1 = handle
		m.C0 = CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
		m.Parent = arm
	end

	-- Handle khong neo / collide
	handle.CanCollide = false
	handle.Massless = true
end

local function bindToolFollow()
	local function onTool(tool)
		if not tool or not tool:IsA("Tool") then return end
		task.defer(function()
			ensureGunOnController(tool)
			if isGunTool(tool) then
				warn("[OKAY] AK/gun tool tren controller:", tool.Name)
			end
		end)
	end

	local existing = c and c:FindFirstChildOfClass("Tool")
	if existing then onTool(existing) end

	keep(c.ChildAdded:Connect(function(ch)
		if ch:IsA("Tool") then onTool(ch) end
	end))

	-- moi ~0.2s: tool bi anim nhét vao physical -> keo lai; pha weld physical
	-- KHONG reset C0 grip moi frame (de anim AK dieu khien)
	local acc = 0
	keep(heartbeat:Connect(function(dt)
		if not c or okayStopping then return end
		acc += dt
		if acc < 0.15 then return end
		acc = 0

		if model then
			local t2 = model:FindFirstChildOfClass("Tool")
			if t2 then
				t2.Parent = c
				ensureGunOnController(t2)
			end
		end

		local tool = c:FindFirstChildOfClass("Tool")
		if tool then
			if model and tool:IsDescendantOf(model) then
				tool.Parent = c
			end
			stripToolWeldsToPhysical(tool)
			-- dam bao grip Part0 = controller arm (anim co the doi Part0)
			local handle = tool:FindFirstChild("Handle")
			local arm = getControllerArm("Right")
			if handle and arm then
				local grip = arm:FindFirstChild("RightGrip")
				if grip and grip:IsA("Motor6D") then
					if grip.Part0 ~= arm then grip.Part0 = arm end
					if grip.Part1 ~= handle then grip.Part1 = handle end
				end
			end
		end
	end))
end


-- ===== Align Physical -> Controller (CFrame) =====
-- Luon align ca tay (cam tool van align) de khong troi / weld lech
-- Reclaim: lech xa hoac gan void -> snap ve controller
local function align(Part0, Part1)
	local att1 = Instance.new("Attachment")
	att1.Name = "att1_" .. Part1.Name
	att1.Parent = Part1

	local lastpos = Part0.Position
	local rot = rad(0.05)
	local con0, con1
	local RECLAIM_DIST = 30 -- studs

	con0 = keep(stepped:Connect(function()
		if not (Part0 and Part1) then
			con0:Disconnect()
			if con1 then con1:Disconnect() end
			return
		end
		pcall(function() Part0.RotVelocity = Part1.RotVelocity end)
	end))

	con1 = keep(heartbeat:Connect(function(delta)
		if not (Part0 and Part1 and att1 and att1.Parent) then
			con0:Disconnect()
			con1:Disconnect()
			return
		end
		-- KHONG skip arm khi cam tool (tranh tay troi / roi void)
		if Part0.Anchored then return end

		local targetCF = Part1.CFrame * att1.CFrame
		local floor = (ws.FallenPartsDestroyHeight or -500) + 2

		-- Reclaim neu mat ownership, lech qua xa, hoac gan void
		local needSnap = Part0.ReceiveAge ~= 0
			or (Part0.Position - targetCF.Position).Magnitude > RECLAIM_DIST
			or Part0.Position.Y < floor + 5

		if needSnap then
			Part0.CFrame = targetCF
			Part0.Velocity = getNetlessVelocity(Part1.AssemblyLinearVelocity)
			lastpos = targetCF.Position
			return
		end

		if Part0.ReceiveAge ~= 0 then return end

		local newcf = targetCF
		local vel = (newcf.Position - lastpos) / math.max(delta, 1e-4)
		Part0.Velocity = getNetlessVelocity(vel)
		if vel.Magnitude < 1 then
			rot = -rot
			newcf = newcf * angles(0, 0, rot)
		end
		lastpos = newcf.Position
		if novoid and newcf.Y < floor then
			newcf = newcf + v3(0, floor - newcf.Y, 0)
		end
		Part0.CFrame = newcf
	end))
end

local function respawnrequest()
	local ccfr = ws.CurrentCamera.CFrame
	local char = lp.Character
	lp.Character = nil
	lp.Character = char
	local con
	con = ws.CurrentCamera.Changed:Connect(function(prop)
		if prop ~= "Parent" and prop ~= "CFrame" then return end
		ws.CurrentCamera.CFrame = ccfr
		con:Disconnect()
	end)
end

-- disable localscripts + stop anims
for _, v in pairs(c:GetDescendants()) do
	if v:IsA("LocalScript") then v.Disabled = true end
end
local hum = c:FindFirstChildOfClass("Humanoid")
if hum then
	for _, t in pairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
	pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
end

-- pair tags
local OLDscripts = {}
for _, v in pairs(c:GetDescendants()) do
	if v.ClassName == "Script" then OLDscripts[v.Name] = true end
end
local scriptNames = {}
for i, v in pairs(c:GetDescendants()) do
	if v:IsA("BasePart") then
		local newName = tostring(i)
		while OLDscripts[newName] do newName = newName .. "_" end
		table.insert(scriptNames, newName)
		Instance.new("Script", v).Name = newName
	end
end

-- =====================================================
-- GELATEK PD: fire died signal SOM SAU, truoc khi clone xong
-- =====================================================
if hasReplicate then
	pcall(function() replicatesignal(lp.ConnectDiedSignalBackend) end)
	warn("[OKAY] Gelatek PD: ConnectDiedSignalBackend fired")
else
	warn("[OKAY] no replicatesignal - PD yeu")
end

respawnrequest()

-- =====================================================
-- CLONE ONLY (Uhhhhhh dual)
-- =====================================================
c.Archivable = true
local cl = c:Clone()
cl.Name = "ControllerClone"

model = Instance.new("Model")
model.Name = "PhysicalShell"
model.Parent = c

for _, v in pairs(c:GetChildren()) do
	if v ~= model then
		v.Parent = model
	end
end

-- Physical humanoid: Gelatek PD props
local hum0 = model:FindFirstChildOfClass("Humanoid")
if hum0 then
	pcall(function()
		hum0.BreakJointsOnDeath = false
		hum0.RequiresNeck = false
	end)
end

-- Destroy joints tren physical TRU Neck (Gelatek hay pha Neck sau;
-- o day giu Neck de on dinh, PD lo bang died signal)
for _, v in pairs(model:GetDescendants()) do
	if v:IsA("JointInstance") and not v:FindFirstAncestorOfClass("Accessory") then
		if v.Name ~= "Neck" then
			pcall(function() v:Destroy() end)
		end
	end
end

-- Controller vao c
cl.Parent = ws
for _, v in pairs(cl:GetChildren()) do
	v.Parent = c
end
pcall(function() cl:Destroy() end)

-- An controller
for _, v in pairs(c:GetDescendants()) do
	if v.Parent and not v:IsDescendantOf(model) then
		if v:IsA("Decal") then
			v.Transparency = 1
		elseif v:IsA("BasePart") then
			v.Transparency = 1
			v.CanCollide = false
			v.Anchored = false
		elseif v:IsA("ForceField") then
			v.Visible = false
		elseif v:IsA("Sound") then
			v.Playing = false
		elseif v:IsA("BillboardGui") or v:IsA("SurfaceGui")
			or v:IsA("ParticleEmitter") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then
			v.Enabled = false
		end
	end
end

-- Physical visible, no collide (netless)
for _, v in pairs(model:GetDescendants()) do
	if v:IsA("BasePart") then
		v.CanCollide = false
	end
end

keep(stepped:Connect(function()
	if not model then return end
	for _, v in pairs(model:GetDescendants()) do
		if v:IsA("BasePart") then v.CanCollide = false end
	end
end))

-- Align
for _, scr in pairs(model:GetDescendants()) do
	if scr.ClassName == "Script" and table.find(scriptNames, scr.Name) then
		local Part0 = scr.Parent
		if Part0:IsA("BasePart") then
			for _, scr1 in pairs(c:GetDescendants()) do
				if scr1.ClassName == "Script" and scr1.Name == scr.Name and not scr1:IsDescendantOf(model) then
					local Part1 = scr1.Parent
					if Part1.ClassName == Part0.ClassName and Part1.Name == Part0.Name then
						align(Part0, Part1)
						pcall(function() scr:Destroy() end)
						pcall(function() scr1:Destroy() end)
						break
					end
				end
			end
		end
	end
end

pcall(bindToolFollow)

-- Void reclaim toan PhysicalShell (backup)
keep(heartbeat:Connect(function()
	if not model or okayStopping then return end
	local floor = (ws.FallenPartsDestroyHeight or -500) + 3
	for _, v in pairs(model:GetDescendants()) do
		if v:IsA("BasePart") and not v.Anchored then
			if v.Position.Y < floor then
				-- tim controller twin theo ten
				local twin = nil
				for _, p in pairs(c:GetChildren()) do
					if p:IsA("BasePart") and p.Name == v.Name and not p:IsDescendantOf(model) then
						twin = p
						break
					end
				end
				if twin then
					v.CFrame = twin.CFrame
					v.AssemblyLinearVelocity = twin.AssemblyLinearVelocity
				else
					v.CFrame = v.CFrame + v3(0, floor - v.Position.Y + 2, 0)
					v.AssemblyLinearVelocity = v3_0
				end
			end
		end
	end
end))

local hum1 = c:FindFirstChildOfClass("Humanoid")
if hum1 then
	pcall(function()
		hum1.BreakJointsOnDeath = false
		hum1.RequiresNeck = false
	end)
end

-- Cam follow Head
local function getHead()
	local h = gp(c, "Head", "BasePart")
	if h and not h:IsDescendantOf(model) then return h end
	return model and gp(model, "Head", "BasePart")
end

-- Shift lock chi chay khi CameraSubject la Humanoid, nen KHONG gan Head lam subject.
-- Muon cam theo dau thi dich Humanoid.CameraOffset.
if hum1 then
	hum1.AutoRotate = true
	ws.CurrentCamera.CameraSubject = hum1
	keep(renderstepped:Connect(function()
		if not c then return end
		local cam = ws.CurrentCamera
		if cam.CameraSubject ~= hum1 then cam.CameraSubject = hum1 end
		if not camFollowHead then return end
		local head, root = gp(c, "Head", "BasePart"), gp(c, "HumanoidRootPart", "BasePart")
		if head and root then
			hum1.CameraOffset = root.CFrame:PointToObjectSpace(head.Position) - v3(0, 1.5, 0)
		end
	end))
end

if hum0 and hum1 then
	hum0:GetPropertyChangedSignal("Jump"):Connect(function()
		hum1.Jump = hum0.Jump
	end)
end

-- =====================================================
-- GELATEK GODMODE
-- =====================================================
local godFired, fakeDead = false, false
local stopConnections = {}
local originalCharacter = c

-- Chan CharacterAdded (PD)
do
	local block = lp.CharacterAdded:Connect(function(newChar)
		if godFired and not okayStopping then
			task.defer(function()
				if newChar and newChar.Parent and newChar ~= originalCharacter then
					pcall(function() newChar:Destroy() end)
					if originalCharacter and originalCharacter.Parent then
						pcall(function() lp.Character = originalCharacter end)
					end
				end
			end)
		end
	end)
	table.insert(stopConnections, block)
end

-- Reset = fake death (Gelatek style)
local rb = Instance.new("BindableEvent")
rb.Parent = c
rb.Event:Connect(function()
	if godFired and not okayStopping then
		fakeDead = true
		pcall(function() if hum1 then hum1.Health = 0 end end)
		pcall(function() if hum0 then hum0.Health = 0 end end)
		if hasReplicate and hum0 then
			pcall(function() replicatesignal(hum0.ServerBreakJoints) end)
		end
		warn("[OKAY] Gelatek PD: Reset = fake death")
		return
	end
	pcall(function() rb:Destroy() end)
	pcall(function() sg:SetCore("ResetButtonCallback", true) end)
	if model then pcall(function() model:BreakJoints() end) end
	if hum0 then pcall(function() hum0.Health = 0 end) end
	respawnrequest()
end)

pcall(function() sg:SetCore("ResetButtonCallback", false) end)

task.spawn(function()
	while c and not okayStopping do
		if fakeDead then
			pcall(function() if hum1 and hum1.Health > 0 then hum1.Health = 0 end end)
			pcall(function() if hum0 and hum0.Health > 0 then hum0.Health = 0 end end)
		end
		twait(0.2)
	end
end)

-- Bat god sau delay (Gelatek cho server nhan died signal)
tdelay(Players.RespawnTime + 0.5, function()
	if okayStopping then return end
	pcall(function() sg:SetCore("ResetButtonCallback", (rb and rb.Parent) and rb or true) end)
	godFired = true
	-- pha Neck physical SAU khi PD ready (Gelatek)
	if model then
		for _, v in pairs(model:GetDescendants()) do
			if v:IsA("Motor6D") and v.Name == "Neck" then
				pcall(function() v:Destroy() end)
			end
		end
	end
	warn("[OKAY] Gelatek PermanentDeath ON")
end)

-- R15 -> R6 controller
if R15toR6 and hum1 and hum1.RigType == Enum.HumanoidRigType.R15 then
	local part = gp(c, "HumanoidRootPart", "BasePart") or gp(c, "UpperTorso", "BasePart")
		or gp(c, "Head", "BasePart") or c:FindFirstChildWhichIsA("BasePart")
	if part then
		local cfr = part.CFrame
		local R6parts = {
			head = { Name = "Head", Size = v3(2,1,1), R15 = { Head = 0 } },
			torso = { Name = "Torso", Size = v3(2,2,1), R15 = { UpperTorso = 0.2, LowerTorso = -0.8 } },
			root = { Name = "HumanoidRootPart", Size = v3(2,2,1), R15 = { HumanoidRootPart = 0 } },
			leftArm = { Name = "Left Arm", Size = v3(1,2,1), R15 = { LeftHand = -0.849, LeftLowerArm = -0.174, LeftUpperArm = 0.415 } },
			rightArm = { Name = "Right Arm", Size = v3(1,2,1), R15 = { RightHand = -0.849, RightLowerArm = -0.174, RightUpperArm = 0.415 } },
			leftLeg = { Name = "Left Leg", Size = v3(1,2,1), R15 = { LeftFoot = -0.85, LeftLowerLeg = -0.29, LeftUpperLeg = 0.49 } },
			rightLeg = { Name = "Right Leg", Size = v3(1,2,1), R15 = { RightFoot = -0.85, RightLowerLeg = -0.29, RightUpperLeg = 0.49 } },
		}
		-- khop R15 nam TRONG tung part, phai quet GetDescendants (chi ban controller)
		for _, v in ipairs(c:GetDescendants()) do
			if (v:IsA("Motor6D") or v:IsA("AnimationConstraint") or v:IsA("BallSocketConstraint"))
				and not (model and v:IsDescendantOf(model))
				and not v:FindFirstAncestorWhichIsA("Accessory")
				and not v:FindFirstAncestorWhichIsA("Tool") then
				v:Destroy()
			end
		end
		part.Archivable = true
		for i, v in pairs(R6parts) do
			local p = part:Clone()
			p:ClearAllChildren()
			p.Name, p.Size, p.CFrame, p.Anchored, p.Transparency, p.CanCollide = v.Name, v.Size, cfr, false, 1, false
			for i1, v1 in pairs(v.R15) do
				local R15part = gp(c, i1, "BasePart")
				local att = R15part and gp(R15part, "att1_" .. i1, "Attachment")
				if R15part then
					local weld = Instance.new("Weld")
					weld.Part0, weld.Part1, weld.C0, weld.C1 = p, R15part, cf(0, v1, 0), cf_0
					weld.Parent = R15part
					R15part.Massless, R15part.Name = true, "R15_" .. i1
					R15part.Parent = p
					if att then att.Position = v3(0, v1, 0) att.Parent = p end
				end
			end
			p.Parent = c
			R6parts[i] = p
		end
		local joints = {
			{ Parent = R6parts.torso, Name = "Neck", Part0 = R6parts.torso, Part1 = R6parts.head,
				C0 = cf(0,1,0,-1,0,0,0,0,1,0,1,0), C1 = cf(0,-0.5,0,-1,0,0,0,0,1,0,1,0) },
			{ Parent = R6parts.root, Name = "RootJoint", Part0 = R6parts.root, Part1 = R6parts.torso,
				C0 = cf(0,0,0,-1,0,0,0,0,1,0,1,0), C1 = cf(0,0,0,-1,0,0,0,0,1,0,1,0) },
			{ Parent = R6parts.torso, Name = "Right Shoulder", Part0 = R6parts.torso, Part1 = R6parts.rightArm,
				C0 = cf(1,0.5,0,0,0,1,0,1,0,-1,0,0), C1 = cf(-0.5,0.5,0,0,0,1,0,1,0,-1,0,0) },
			{ Parent = R6parts.torso, Name = "Left Shoulder", Part0 = R6parts.torso, Part1 = R6parts.leftArm,
				C0 = cf(-1,0.5,0,0,0,-1,0,1,0,1,0,0), C1 = cf(0.5,0.5,0,0,0,-1,0,1,0,1,0,0) },
			{ Parent = R6parts.torso, Name = "Right Hip", Part0 = R6parts.torso, Part1 = R6parts.rightLeg,
				C0 = cf(1,-1,0,0,0,1,0,1,0,-1,0,0), C1 = cf(0.5,1,0,0,0,1,0,1,0,-1,0,0) },
			{ Parent = R6parts.torso, Name = "Left Hip", Part0 = R6parts.torso, Part1 = R6parts.leftLeg,
				C0 = cf(-1,-1,0,0,0,-1,0,1,0,1,0,0), C1 = cf(-0.5,1,0,0,0,-1,0,1,0,1,0,0) },
		}
		for _, v in pairs(joints) do
			local j = Instance.new("Motor6D")
			for prop, val in pairs(v) do j[prop] = val end
		end
		hum1.RigType = Enum.HumanoidRigType.R6
		hum1.HipHeight = 0
	end
end

-- AN MAU
if hideHealth then
	pcall(function() sg:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false) end)
	for _, h in pairs({hum0, hum1}) do
		pcall(function() h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff end)
	end
end

-- STOP [K] — tat nhe, KHONG Kill / ResetLocalPlayer / Character=nil (tranh disconnect)
do
	local gui = Instance.new("ScreenGui")
	gui.Name = "OkayStopGui"
	gui.ResetOnSpawn = false
	gui.Parent = lp:WaitForChild("PlayerGui")

	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(120, 36)
	b.Position = UDim2.new(0, 12, 0.5, -18)
	b.BackgroundColor3 = Color3.fromRGB(140, 48, 70)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.Text = "STOP  [K]"
	b.Parent = gui
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

	local stopped = false
	local function stop()
		if stopped then return end
		stopped = true
		okayStopping = true
		godFired = false
		fakeDead = false
		b.Text = "DANG TAT..."
		b.Size = UDim2.fromOffset(160, 36)

		-- 1) Mo khoa CharacterAdded + ngat align (quan trong)
		for _, conn in ipairs(stopConnections) do
			pcall(function() conn:Disconnect() end)
		end
		table.clear(stopConnections)
		for _, conn in ipairs(loops) do
			pcall(function() conn:Disconnect() end)
		end
		table.clear(loops)

		if hideHealth then
			pcall(function() sg:SetCoreGuiEnabled(Enum.CoreGuiType.Health, true) end)
		end

		-- 2) Tra nut Reset mac dinh
		pcall(function() rb:Destroy() end)
		pcall(function() sg:SetCore("ResetButtonCallback", true) end)

		-- 3) Cam ve humanoid hien tai
		pcall(function()
			if hum1 and hum1.Parent then
				ws.CurrentCamera.CameraSubject = hum1
				pcall(function() hum1.CameraOffset = Vector3.zero end)
			elseif hum0 and hum0.Parent then
				ws.CurrentCamera.CameraSubject = hum0
			end
			ws.CurrentCamera.CameraType = Enum.CameraType.Custom
		end)

		local oldChar = originalCharacter
		local function isNewChar()
			local now = lp.Character
			return now ~= nil and now ~= oldChar and now.Parent ~= nil
		end
		local function waitNew(seconds)
			local t = os.clock() + seconds
			while not isNewChar() and os.clock() < t do twait(0.2) end
			return isNewChar()
		end

		task.spawn(function()
			-- tat kieu Gelatek: thu lan luot, co nhan vat moi la dung
			local function signal(name)
				if not hasReplicate then return false end
				return pcall(function() replicatesignal(lp[name]) end)
			end
			local steps = {
				{ "Kill", function() return signal("Kill") end },
				{ "Health=0", function()
					return pcall(function()
						hum0.BreakJointsOnDeath = true
						hum0.Health = 0
						hum0:ChangeState(Enum.HumanoidStateType.Dead)
					end)
				end },
				{ "ConnectDiedSignalBackend", function() return signal("ConnectDiedSignalBackend") end },
				{ "Kill lan 2", function() return signal("Kill") end },
			}
			for i, step in ipairs(steps) do
				if isNewChar() then break end
				b.Text = "HOI SINH " .. i .. "/" .. #steps
				local ok = step[2]()
				warn("[OKAY] STOP buoc", i, step[1], "gui:", ok)
				local got = waitNew(Players.RespawnTime + 4)
				warn("[OKAY] STOP buoc", i, "respawn:", got)
			end

			if not isNewChar() then
				b.Text = "REJOIN (bam vao)"
				b.Size = UDim2.fromOffset(200, 36)
				warn("[OKAY] server khong respawn, bam nut de vao lai server")
				b.Activated:Connect(function()
					game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
				end)
				return
			end

			local nh = lp.Character:WaitForChild("Humanoid", 6)
			if nh then ws.CurrentCamera.CameraSubject = nh end
			ws.CurrentCamera.CameraType = Enum.CameraType.Custom
			pcall(function() if oldChar then oldChar:Destroy() end end)
			gui:Destroy()
			warn("[OKAY] da tat reanimate")
		end)
	end

	b.Activated:Connect(stop)
	table.insert(stopConnections, uis.InputBegan:Connect(function(i, t)
		if not t and i.KeyCode == Enum.KeyCode.K then stop() end
	end))
end

print("[OKAY] Dual Clone + Gelatek PD + AK tool | STOP an toan (khong disconnect)")
