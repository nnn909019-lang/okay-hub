-- OKAY GELATEK: Gelatek Reanimate (Gelatekussy) ban da sua trong Uhhhhhh modded (mxsynry/Uhhhhhh)
-- Tach rieng phan Gelatek; fling / bullet bi khoa tat. Nut STOP [K]. Tu nap okay script v32.
local Env = (getgenv and getgenv()) or shared
if Env.OkayGelatek then warn("[OKAY] Gelatek dang chay roi") return end
if Env.__OKAY_SCRIPT_V32_ACTIVE then warn("[OKAY] v32 da chay truoc: vao lai game roi chi chay file nay") return end
local Players = game:GetService("Players")
local player = Players.LocalPlayer
if not player.Character then player.CharacterAdded:Wait() end
Env.OkayGelatek = true
local token = "okay-" .. tostring(os.clock())
Env.UhhhhhhTBZGelatekRunToken = token
Env.Stopped = false
Env.UhhhhhhTBZGelatekDeathRunning, Env.UhhhhhhTBZGelatekControllerReady, Env.UhhhhhhTBZGelatekStartupError = nil, nil, nil
Env.GelatekReanimateConfig = {
	RunToken = token, AnimationsDisabled = true, PermanentDeath = false,
	CFrameFirst = true, ManagedHeadFollower = true, CurrentAngleHeadOnly = true,
	AlignReanimate = false, FasterHeartbeat = false, DynamicalVelocity = false,
	LoadLibrary = false, DetailedCredits = false, TorsoFling = false, BulletEnabled = false,
}

local function RunGelatek()


local Global = (getgenv and getgenv()) or shared
-- [[ Services ]] --
local Speed = tick()
local Players = game:FindFirstChildOfClass("Players")
local UserInputService = game:FindFirstChildOfClass("UserInputService")
local TestService = game:FindFirstChildOfClass("TestService")
local RunService = game:FindFirstChildOfClass("RunService")
local StarterGui = game:FindFirstChildOfClass("StarterGui")
local CoreGui = game:FindFirstChildOfClass("CoreGui")
local Player = Players.LocalPlayer
local HubMode = Global.HubMode or false

-- [[ Variables ]] --
local Events = {}
local BodyVels = {}
local UhhhhhhTBZCreatedObjects = {}
local UhhhhhhTBZOwnershipClaims = setmetatable({}, {__mode="k"})
local function UhhhhhhTBZPauseOwnershipClaims()
    for Root,Mover in pairs(UhhhhhhTBZOwnershipClaims) do
        if Mover.Parent then Mover.MaxForce=Vector3.zero
        else UhhhhhhTBZOwnershipClaims[Root]=nil end
    end
end
-- This patch runs before Gelatek declares its local Config table.
local UhhhhhhTBZRunToken = (Global.GelatekReanimateConfig or {}).RunToken
local UhhhhhhTBZControllerOwners = Global.UhhhhhhTBZGelatekControllerOwners
if type(UhhhhhhTBZControllerOwners) ~= "table" then
	UhhhhhhTBZControllerOwners = setmetatable({}, {__mode = "k"})
	Global.UhhhhhhTBZGelatekControllerOwners = UhhhhhhTBZControllerOwners
end
local function UhhhhhhTBZOwnController(Rig)
	if Rig then UhhhhhhTBZControllerOwners[Rig] = UhhhhhhTBZRunToken end
	return Rig
end
local function UhhhhhhTBZRunActive()
	return UhhhhhhTBZRunToken ~= nil
		and Global.UhhhhhhTBZGelatekRunToken == UhhhhhhTBZRunToken
		and Global.Stopped ~= true
end
local function UhhhhhhTBZJointParts(Joint)
	local Ok, Part0, Part1 = pcall(function()
		return Joint.Part0, Joint.Part1
	end)
	if Ok and Part0 and Part1 and Part0:IsA("BasePart") and Part1:IsA("BasePart") then return Part0, Part1 end
	local Read, Attachment0, Attachment1 = pcall(function()
		return Joint.Attachment0, Joint.Attachment1
	end)
	if Read and Attachment0 and Attachment1 then
		return Attachment0:FindFirstAncestorWhichIsA("BasePart"),
			Attachment1:FindFirstAncestorWhichIsA("BasePart")
	end
	return nil, nil
end
local function UhhhhhhTBZTrack(Object)
	table.insert(UhhhhhhTBZCreatedObjects, Object)
	return Object
end
local Root_Offset = 0.02
local Velocity = Vector3.new(0,0,-25.8)
local SpawnPoint = workspace:FindFirstChildOfClass("SpawnLocation",true) and workspace:FindFirstChildOfClass("SpawnLocation",true) or CFrame.new(0,20,0)

-- [[ Functions ]] --
local setfflag = setfflag or function(flag,bool) game:DefineFastFlag(flag,bool) end
local isnetworkowner = isnetworkowner or function(Part) return Part.ReceiveAge == 0 end
local sethiddenproperty = sethiddenproperty or set_hidden_property or function() end 
	
-- [[ Checking Settings ]] --
local Config = Global.GelatekReanimateConfig or {}
Global.TableOfEvents = {}

--[[ Ownership ]] --
local DisableTweaks = Config.DisableTweaks or false -- Disables Net-Boosting Tweaks
local DynamicalVelocity = Config.DynamicalVelocity or false -- Enables Dynamical/Movement Velocity

-- [[ Details ]] --
local DetailedCredits = Config.DetailedCredits or false -- Detailed Credits lol

-- [[ Rig Settings ]] --
local AreAnimationsDisabled = Config.AnimationsDisabled or false -- Disable Anims
local IsPermaDeath = Config.PermanentDeath or false -- Permanent Death

-- [[ R15 Stuff ]] --
local R15ToR6 = Config.R15ToR6 or false -- Convert R15 To R6

-- [[ Align Reanimate ]] --
local AlignReanimate = false -- Align Reanimate
local MaxAlignReanimate = Config.FullForceAlign or false -- Maximazes Align Position Force by making another one, might be less stable but no longer wacky

local FasterHeartbeat = Config.FasterHeartbeat or false
-- Uses Newer Runservices, which makes artifical event x2 times faster than heartbeat, can affect fps. 

-- [[ Extra ]] --
local BreakAccessoryWelds = Config.BreakAccessoryWelds == true and IsPermaDeath == false -- Detach REAL handles; controller accessory welds stay intact
local DontBreakHairWelds = Config.DontBreakHairWelds or false -- Legacy selective non-PD behavior when break-all is disabled
local IsLoadLibraryEnabled = Config.LoadLibrary or false -- LoadLibrary
local TeleportBackWhenVoided = Config.TeleportBackWhenVoided or false -- Teleports back to surface whenever you fall into void
local OldVelocityMethod = Config.OldVelocityMethod or false -- Self Explainatory

-- [[ Flinging Methods ]] --
local IsTorsoFling = false -- Torso/Collision Fling
local IsBulletEnabled = false -- Enable Bullet
local BulletConfig = Config.BulletConfig or {}
local BulletAfterReanim = BulletConfig.RunAfterReanimate or false -- Run After Reanimate
local LockBulletOnTorso = BulletConfig.LockBulletOnTorso or false -- Lock Bullet On Torso
if IsTorsoFling == true and IsBulletEnabled == true then
	IsTorsoFling = false
end

task.spawn(function()
local StartupOk, StartupError = xpcall(function()
-- [[ Custom Functions ]] --
local UhhhhhhTBZGelatekBodyHideTargets = setmetatable({}, {__mode = "k"})
local UhhhhhhTBZGelatekBodyHideTargetFolder = Instance.new("Folder")
UhhhhhhTBZGelatekBodyHideTargetFolder.Name = "GelatekBodyHideTargets"
UhhhhhhTBZGelatekBodyHideTargetFolder.Parent = workspace
Global.UhhhhhhTBZGelatekBodyHideTargetFolder = UhhhhhhTBZGelatekBodyHideTargetFolder
local function UhhhhhhGetGelatekBodyHideTarget(Part1, PartName)
	local Target = UhhhhhhTBZGelatekBodyHideTargets[Part1]
	if not Target or not Target.Parent then
		Target = Instance.new("Part")
		Target.Name = tostring(PartName or Part1.Name) .. " Gelatek Hide Target"
		Target.Transparency = 1
		Target.Anchored = true
		Target.CanCollide = false
		Target.CanQuery = false
		Target.CanTouch = false
		Target.CastShadow = false
		Target.Archivable = false
		Target.Parent = UhhhhhhTBZGelatekBodyHideTargetFolder
		UhhhhhhTBZGelatekBodyHideTargets[Part1] = Target
	end
	Target.Size = Part1.Size
	local HiddenY = tonumber(Global.UhhhhhhTBZGelatekHiddenPartsY) or -495
	local Position = Part1.Position
	local X = Position.X == Position.X and Position.X or 0
	local Z = Position.Z == Position.Z and Position.Z or 0
	Target.CFrame = CFrame.new(X, HiddenY, Z) * Part1.CFrame.Rotation
	return Target
end
local function UhhhhhhResolveBodyHideTarget(Part0, Part1)
	local Resolver = Global.UhhhhhhTBZGetBodyHideTargetInfo
	if type(Resolver) == "function" then
		local Success, ShouldHide, PartName = pcall(Resolver, Part0, Part1)
		if Success and ShouldHide == true then
			return UhhhhhhGetGelatekBodyHideTarget(Part1, PartName)
		end
	end
	return Part1
end
local function UhhhhhhTBZFinitePose(Value)
	if typeof(Value) ~= "CFrame" then return false end
	for _, Component in ipairs({Value:GetComponents()}) do
		if Component ~= Component or math.abs(Component) == math.huge then return false end
	end
	return true
end
local CFrameAlign = function(Part0, Part1, Position, Angle)
    if not Part0 or not Part0.Parent then return end
    if Global.UhhhhhhTBZGelatekPDTransitionPending then return end
    local Physical=Global.RealChar
    local Assembly=Part0.AssemblyRootPart or Part0
    if Physical and (not Part0:IsDescendantOf(Physical) or not Assembly:IsDescendantOf(Physical)) then return end
    local ControllerRoot=Global.UhhhhhhTBZGelatekControllerRoot
    if ControllerRoot and ControllerRoot.AssemblyRootPart==Assembly then return end
    if not Part1 or not Part1.Parent or not UhhhhhhTBZFinitePose(Part1.CFrame) then
        Global.UhhhhhhTBZGelatekAlignStats=Global.UhhhhhhTBZGelatekAlignStats or setmetatable({}, {__mode="k"})
        local Stat=Global.UhhhhhhTBZGelatekAlignStats[Part0] or {Calls=0,OwnedCalls=0,UnownedCalls=0}
        Global.UhhhhhhTBZGelatekAlignStats[Part0]=Stat
        Stat.LastBlockedReason,Stat.LastPhysicalWriteAt="missing or invalid controller target",nil
        return
    end
	if Config.ManagedHeadFollower == true and Part0 and Part0.Name == "Head" then
		-- The backend authorizes only the current, actually detached Head.
		-- Launch-time PD can be stale after Reset; an intact Neck stays blocked.
		local Ready = Global.UhhhhhhTBZGelatekPDHeadWriterReady
		local ReadyOk, IsReady = false, false
		if type(Ready) == "function" then ReadyOk, IsReady = pcall(Ready, Part0) end
		if ReadyOk and IsReady == true then return end
		local Allowed = Global.UhhhhhhTBZGelatekHeadFallbackAllowed
		local AllowedOk, CanFallback = false, false
		if type(Allowed) == "function" then AllowedOk, CanFallback = pcall(Allowed, Part0) end
		if not AllowedOk or CanFallback ~= true then return end
	end
	Part1 = UhhhhhhResolveBodyHideTarget(Part0, Part1)
	local CFrame_Position = Position or CFrame.new()

	Global.UhhhhhhTBZGelatekAlignStats =
		Global.UhhhhhhTBZGelatekAlignStats or setmetatable({}, {__mode = "k"})
	local UhhhhhhAlignStat = Global.UhhhhhhTBZGelatekAlignStats[Part0]
	if not UhhhhhhAlignStat then
		UhhhhhhAlignStat = {Calls = 0, OwnedCalls = 0, UnownedCalls = 0}
		Global.UhhhhhhTBZGelatekAlignStats[Part0] = UhhhhhhAlignStat
	end
	UhhhhhhAlignStat.Calls += 1
	UhhhhhhAlignStat.Part0Name = Part0.Name
	UhhhhhhAlignStat.Part1Name = Part1.Name
	UhhhhhhAlignStat.LastTime = os.clock()
	local UhhhhhhOwnerOk, UhhhhhhOwned = pcall(isnetworkowner, Part0.AssemblyRootPart or Part0)
	UhhhhhhOwned = UhhhhhhOwnerOk and UhhhhhhOwned == true
	UhhhhhhAlignStat.NetworkOwned = UhhhhhhOwned
	if UhhhhhhOwned then
		UhhhhhhAlignStat.OwnedCalls += 1
	else
		UhhhhhhAlignStat.UnownedCalls += 1
	end
	local CFrame_Angle = Angle or CFrame.Angles(0,0,0)
	if UhhhhhhOwned == true then
		local CharacterSpacingScale = tonumber(Global.UhhhhhhTBZGelatekCharacterSpacingScale) or 1
		CFrame_Position = CFrame_Position.Rotation + CFrame_Position.Position * CharacterSpacingScale
		local TargetPose = Part1.CFrame
		local PoseReader = Global.UhhhhhhTBZGelatekControllerBodyPose
		if type(PoseReader) == "function" then
			local Ok, Pose = pcall(PoseReader, Part1)
			if Ok and typeof(Pose) == "CFrame" then TargetPose = Pose end
		end
		local TargetCFrame = TargetPose * CFrame_Position * CFrame_Angle
		if type(Config.ResolvePhysicalPose)=="function" then
			TargetCFrame=Config.ResolvePhysicalPose(Part0,Part1,TargetCFrame)
		end
		if not UhhhhhhTBZFinitePose(TargetCFrame) then
			UhhhhhhAlignStat.LastBlockedReason = "invalid controller limb pose"
			UhhhhhhAlignStat.LastPhysicalWriteAt=nil
			-- No usable pose: stop submitting support and let physics continue.
			return
		end
		UhhhhhhAlignStat.LastBlockedReason = nil
		-- Body hiding already resolves a dedicated target. Per-part clamping
		-- distorted body/accessory spacing during void falls.
		if Global.UhhhhhhTBZGelatekAntiSleep == true then
			TargetCFrame += Vector3.new(0, math.sin(os.clock() * 15) * 0.0015, 0)
		end
		UhhhhhhAlignStat.TargetCFrame = TargetCFrame
		UhhhhhhAlignStat.ErrorBefore =
			(Part0.Position - TargetCFrame.Position).Magnitude
		local ConnectedRoot = Global.UhhhhhhTBZGelatekConnectedBodyRoot
		if type(ConnectedRoot)=="function" then
			local Ok, Root = pcall(ConnectedRoot,Part0)
			if Ok and Root then
				local Group=Config.R15GroupName
				local InGroup=type(Group)=="function" and Root.Parent==Physical and Group(Part0.Name)==Group(Root.Name)
				UhhhhhhAlignStat.LastBlockedReason = not InGroup and "waiting for physical body assembly separation" or nil
				UhhhhhhAlignStat.AssemblyFollower = InGroup and Root.Name or nil
				if Root~=Part0 then UhhhhhhAlignStat.LastPhysicalWriteAt=nil end
				return
			end
		end
		local UhhhhhhTorsoHandled = false
		local UhhhhhhTorsoWriter = Global.UhhhhhhTBZGelatekTorsoWriter
		if type(UhhhhhhTorsoWriter) == "function" then
			local WriterOk, WriterResult = pcall(
				UhhhhhhTorsoWriter,
				Part0,
				Part1,
				TargetCFrame
			)
			UhhhhhhTorsoHandled = WriterOk and WriterResult == true
			if not WriterOk then
				UhhhhhhAlignStat.TorsoWriterError = tostring(WriterResult)
			end
		end
		if not UhhhhhhTorsoHandled then
			if false then -- full-pose core corrections do not need a Position-only prewrite
				local PositionError = (Part0.Position - TargetCFrame.Position).Magnitude
				if PositionError > 0.01 then
					Part0.Position = TargetCFrame.Position
				end
			end
			Part0.CFrame = TargetCFrame
			if Config.MarkBodyPose then Config.MarkBodyPose(Part0,TargetCFrame) end
			UhhhhhhAlignStat.LastPhysicalWriteAt=os.clock()
		end
		UhhhhhhAlignStat.TorsoWriterHandled = UhhhhhhTorsoHandled
		UhhhhhhAlignStat.ErrorAfter =
			(Part0.Position - TargetCFrame.Position).Magnitude
		if Part0:FindFirstChild("OwnershipCheck") then
			Part0:FindFirstChild("OwnershipCheck").Transparency = 1
			Part0:FindFirstChild("OwnershipCheck").SurfaceTransparency = 1
		end
	elseif UhhhhhhOwned == false then
		if Part0:FindFirstChild("OwnershipCheck") then
			Part0:FindFirstChild("OwnershipCheck").Transparency = 0
			Part0:FindFirstChild("OwnershipCheck").SurfaceTransparency = 1
		end
	end
end
local Align = function(Part0, Part1, Position, Orientation)
	if Config.ManagedHeadFollower == true
		and Part0 and Part0.Name == "Head"
	then return end
	local NormalPart1 = Part1
	Part1 = UhhhhhhResolveBodyHideTarget(Part0, NormalPart1)
	local AlignPosition = UhhhhhhTBZTrack(Instance.new("AlignPosition")); do
		AlignPosition.MaxForce = 66666666666
		AlignPosition.RigidityEnabled = true
		AlignPosition.Responsiveness = 200
		AlignPosition.Name = "AlignPosition_1"
		AlignPosition.Parent = Part0
	end

	local AlignOrientation = UhhhhhhTBZTrack(Instance.new("AlignOrientation")); do
		AlignOrientation.MaxTorque = 9e9 -- Better To Decrease this to avoid weird movement on R15.
		AlignOrientation.Responsiveness = 200
		AlignOrientation.Name = "AlignOrientation"
		AlignOrientation.Parent = Part0
	end

	local Attachment1 = UhhhhhhTBZTrack(Instance.new("Attachment")); do
		local BasePosition
		if typeof(Position) == "Vector3" then
			BasePosition = Position
		elseif typeof(Position) == "CFrame" then
			BasePosition = Position.Position
		elseif type(Position) == "number" then
			BasePosition = Vector3.new(0, Position, 0)
		else
			BasePosition = Vector3.new(0,0,0)
		end
		Attachment1:SetAttribute("UhhhhhhCharacterSpacingBasePosition", BasePosition)
		Attachment1.Position = BasePosition * (tonumber(Global.UhhhhhhTBZGelatekCharacterSpacingScale) or 1)
		local BaseOrientation
		if typeof(Orientation) == "Vector3" then
			BaseOrientation = Orientation
		elseif typeof(Orientation) == "CFrame" then
			local X, Y, Z = Orientation:ToOrientation()
			BaseOrientation = Vector3.new(math.deg(X), math.deg(Y), math.deg(Z))
		elseif type(Orientation) == "number" then
			BaseOrientation = Vector3.new(0, 0, Orientation)
		else
			BaseOrientation = Vector3.new(0,0,0)
		end
		Attachment1.Orientation = BaseOrientation
		Attachment1.Name = "Attachment_1"
		Attachment1.Parent = Part0
	end

	local Attachment2 = UhhhhhhTBZTrack(Instance.new("Attachment")); do
		Attachment2.Name = "GelatekATT2"
		Attachment2.Parent = Part1
	end
	table.insert(Events, RunService.PreSimulation:Connect(function()
		local Target = UhhhhhhResolveBodyHideTarget(Part0, NormalPart1)
		if Target and Target.Parent and Attachment2.Parent ~= Target then
			Attachment2.Parent = Target
		end
		local AntiSleep = Global.UhhhhhhTBZGelatekAntiSleep == true
			and math.sin(os.clock() * 15) * 0.0015 or 0
		Attachment2.Position = Vector3.new(0, AntiSleep, 0)
	end))

	AlignPosition.Attachment0 = Attachment1
	AlignPosition.Attachment1 = Attachment2
	AlignOrientation.Attachment0 = Attachment1
	AlignOrientation.Attachment1 = Attachment2

	if MaxAlignReanimate == true then
		task.spawn(function()
			repeat task.wait() until not UhhhhhhTBZRunActive() or not Part0.Parent or isnetworkowner(Part0) == true
			if not UhhhhhhTBZRunActive() or not Part0.Parent then return end
			task.wait(0.05) -- Avoiding Bugs
			if not UhhhhhhTBZRunActive() or not Part0.Parent or not Attachment1.Parent or not Attachment2.Parent then return end
			local AlignPosition2 = UhhhhhhTBZTrack(Instance.new("AlignPosition")); do
				AlignPosition2.Name = "GelatekAP2"
				AlignPosition2.RigidityEnabled = true
				AlignPosition2.Parent = Part0
			end
			AlignPosition2.Attachment0 = Attachment1
			AlignPosition2.Attachment1 = Attachment2
		end)
	end
end
local Notification = function(Title, Text, Duration)
	StarterGui:SetCore("SendNotification", {
		Title = Title or "Unknown",
		Text = Text or "Unknown",
		Duration = Duration or 3
	})
end
local ReCreateWelds = function(Model, Accessory) 
	-- [[ Inspiration from DevForum Post made by admin. ]] --
	local Handle = Accessory:FindFirstChild("Handle")
	pcall(function() Handle:FindFirstChildOfClass("Weld"):Destroy() end)
	local NewWeld = Instance.new("Weld")
	NewWeld.Name = "AccessoryWeld"
	NewWeld.Part0 = Handle
	local Attachment = Handle:FindFirstChildOfClass("Attachment")
	if Attachment then
		NewWeld.C0 = Attachment.CFrame
		NewWeld.C1 = Model:FindFirstChild(tostring(Attachment), true).CFrame
		NewWeld.Part1 = Model:FindFirstChild(tostring(Attachment), true).Parent
	else
		NewWeld.Part1 = Model:FindFirstChild("Head")
		NewWeld.C1 = CFrame.new(0,Model:FindFirstChild("Head").Size.Y / 2,0) * Accessory.AttachmentPoint:Inverse()
	end
	Handle.CFrame = NewWeld.Part1.CFrame * NewWeld.C1 * NewWeld.C0:Inverse()
	NewWeld.Parent = Accessory.Handle
end

-- Auxiliary events use the direct signal; core pose writers have their
-- own simulation/render callbacks, not a deferred PD relay.
local ArtificalEvent = RunService.PostSimulation
local R6Animate = function()
    local a=game.Players.LocalPlayer.Character;local b=a:WaitForChild("Torso")local c=b:WaitForChild("Right Shoulder")local d=b:WaitForChild("Left Shoulder")local e=b:WaitForChild("Right Hip")local f=b:WaitForChild("Left Hip")local g=b:WaitForChild("Neck")local h=a:WaitForChild("Humanoid")local i="Standing"local j=""local k=nil;local l=nil;local m=nil;local n=1.0;local o={}local p={idle={{id="rbxassetid://180435571",weight=9},{id="rbxassetid://180435792",weight=1}},walk={{id="rbxassetid://180426354",weight=10}},run={{id="rbxassetid://180426354",weight=10}},jump={{id="rbxassetid://125750702",weight=10}},fall={{id="rbxassetid://180436148",weight=10}},climb={{id="rbxassetid://180436334",weight=10}},sit={{id="rbxassetid://178130996",weight=10}},toolnone={{id="rbxassetid://182393478",weight=10}},toolslash={{id="rbxassetid://129967390",weight=10}},toollunge={{id="rbxassetid://129967478",weight=10}},wave={{id="rbxassetid://128777973",weight=10}},point={{id="rbxassetid://128853357",weight=10}},dance1={{id="rbxassetid://182435998",weight=10},{id="rbxassetid://182491037",weight=10},{id="rbxassetid://182491065",weight=10}},dance2={{id="rbxassetid://182436842",weight=10},{id="rbxassetid://182491248",weight=10},{id="rbxassetid://182491277",weight=10}},dance3={{id="rbxassetid://182436935",weight=10},{id="rbxassetid://182491368",weight=10},{id="rbxassetid://182491423",weight=10}},laugh={{id="rbxassetid://129423131",weight=10}},cheer={{id="rbxassetid://129423030",weight=10}}}local q={"dance1","dance2","dance3"}local r={wave=false,point=false,dance1=true,dance2=true,dance3=true,laugh=false,cheer=false}function configureAnimationSet(s,t)if o[s]~=nil then for u,v in pairs(o[s].connections)do v:disconnect()end end;o[s]={}o[s].count=0;o[s].totalWeight=0;o[s].connections={}local w=script:FindFirstChild(s)if w~=nil then table.insert(o[s].connections,w.ChildAdded:connect(function(x)configureAnimationSet(s,t)end))table.insert(o[s].connections,w.ChildRemoved:connect(function(x)configureAnimationSet(s,t)end))local y=1;for u,z in pairs(w:GetChildren())do if z:IsA("Animation")then table.insert(o[s].connections,z.Changed:connect(function(A)configureAnimationSet(s,t)end))o[s][y]={}o[s][y].anim=z;local B=z:FindFirstChild("Weight")if B==nil then o[s][y].weight=1 else o[s][y].weight=B.Value end;o[s].count=o[s].count+1;o[s].totalWeight=o[s].totalWeight+o[s][y].weight;y=y+1 end end end;if o[s].count<=0 then for y,C in pairs(t)do o[s][y]={}o[s][y].anim=Instance.new("Animation")o[s][y].anim.Name=s;o[s][y].anim.AnimationId=C.id;o[s][y].weight=C.weight;o[s].count=o[s].count+1;o[s].totalWeight=o[s].totalWeight+C.weight end end end;function scriptChildModified(x)local t=p[x.Name]if t~=nil then configureAnimationSet(x.Name,t)end end;script.ChildAdded:connect(scriptChildModified)script.ChildRemoved:connect(scriptChildModified)for s,t in pairs(p)do configureAnimationSet(s,t)end;local D="None"local E=0;local F=0;local G=0.3;local H=0.1;local I=0.3;local J=0.75;function stopAllAnimations()local K=j;if r[K]~=nil and r[K]==false then K="idle"end;j=""k=nil;if m~=nil then m:disconnect()end;if l~=nil then l:Stop()l:Destroy()l=nil end;return K end;function setAnimationSpeed(L)if L~=n then n=L;l:AdjustSpeed(n)end end;function keyFrameReachedFunc(M)if M=="End"then local N=j;if r[N]~=nil and r[N]==false then N="idle"end;local O=n;playAnimation(N,0.0,h)setAnimationSpeed(O)end end;function playAnimation(P,Q,R)if not UhhhhhhTBZRunActive() or a:GetAttribute("_UhhhhhhAnimationRefresh") == true or a:GetAttribute("MovementInit") == true or a:GetAttribute("IsDancing") == true then stopAllAnimations();stopToolAnimations();return end;pcall(function()local S=math.random(1,o[P].totalWeight)local T=S;local y=1;while S>o[P][y].weight do S=S-o[P][y].weight;y=y+1 end;local C=o[P][y].anim;if C~=k then if l~=nil then l:Stop(Q)l:Destroy()end;n=1.0;l=R:LoadAnimation(C)l.Priority=Enum.AnimationPriority.Core;l:Play(Q)j=P;k=C;if m~=nil then m:disconnect()end;m=l.KeyframeReached:connect(keyFrameReachedFunc)end end)end;local U=""local V=nil;local W=nil;local X=nil;function toolKeyFrameReachedFunc(M)if M=="End"then playToolAnimation(U,0.0,h)end end;function playToolAnimation(P,Q,R,Y)local S=math.random(1,o[P].totalWeight)local T=S;local y=1;while S>o[P][y].weight do S=S-o[P][y].weight;y=y+1 end;local C=o[P][y].anim;if W~=C then if V~=nil then V:Stop()V:Destroy()Q=0 end;V=R:LoadAnimation(C)if Y then V.Priority=Y end;V:Play(Q)U=P;W=C;X=V.KeyframeReached:connect(toolKeyFrameReachedFunc)end end;function stopToolAnimations()local K=U;if X~=nil then X:disconnect()end;U=""W=nil;if V~=nil then V:Stop()V:Destroy()V=nil end;return K end;function onRunning(L)pcall(function()if L>0.01 then playAnimation("walk",0.1,h)if k and k.AnimationId=="rbxassetid://180426354"then setAnimationSpeed(L/14.5)end;i="Running"else if r[j]==nil then playAnimation("idle",0.1,h)i="Standing"end end end)end;function onDied()i="Dead"end;function onJumping()playAnimation("jump",0.1,h)F=G;i="Jumping"end;function onClimbing(L)playAnimation("climb",0.1,h)setAnimationSpeed(L/12.0)i="Climbing"end;function onGettingUp()i="GettingUp"end;function onFreeFall()if F<=0 then playAnimation("fall",I,h)end;i="FreeFall"end;function onFallingDown()i="FallingDown"end;function onSeated()i="Seated"end;function onPlatformStanding()i="PlatformStanding"end;function onSwimming(L)if L>0 then i="Running"else i="Standing"end end;function getTool()for u,Z in ipairs(a:GetChildren())do if Z.className=="Tool"then return Z end end;return nil end;function getToolAnim(_)for u,a0 in ipairs(_:GetChildren())do if a0.Name=="toolanim"and a0.className=="StringValue"then return a0 end end;return nil end;function animateTool()if D=="None"then playToolAnimation("toolnone",H,h,Enum.AnimationPriority.Idle)return end;if D=="Slash"then playToolAnimation("toolslash",0,h,Enum.AnimationPriority.Action)return end;if D=="Lunge"then playToolAnimation("toollunge",0,h,Enum.AnimationPriority.Action)return end end;function moveSit()c.MaxVelocity=0.15;d.MaxVelocity=0.15;c:SetDesiredAngle(3.14/2)d:SetDesiredAngle(-3.14/2)e:SetDesiredAngle(3.14/2)f:SetDesiredAngle(-3.14/2)end;local a1=0;function move(a2)if not UhhhhhhTBZRunActive() or a:GetAttribute("_UhhhhhhAnimationRefresh") == true or a:GetAttribute("MovementInit") == true or a:GetAttribute("IsDancing") == true then stopAllAnimations();stopToolAnimations();return end;local a3=1;local a4=1;local a5=a2-a1;a1=a2;local a6=0;local a7=false;if F>0 then F=F-a5 end;if i=="FreeFall"and F<=0 then playAnimation("fall",I,h)elseif i=="Seated"then playAnimation("sit",0.5,h)return elseif i=="Running"then playAnimation("walk",0.1,h)elseif i=="Dead"or i=="GettingUp"or i=="FallingDown"or i=="Seated"or i=="PlatformStanding"then stopAllAnimations()a3=0.1;a4=1;a7=true end;if a7 then local a8=a3*math.sin(a2*a4)c:SetDesiredAngle(a8+a6)d:SetDesiredAngle(a8-a6)e:SetDesiredAngle(-a8)f:SetDesiredAngle(-a8)end;local _=getTool()if _ and _:FindFirstChild("Handle")then local a9=getToolAnim(_)if a9 then D=a9.Value;a9.Parent=nil;E=a2+.3 end;if a2>E then E=0;D="None"end;animateTool()else stopToolAnimations()D="None"W=nil;E=0 end end;table.insert(Events,h.Died:connect(onDied))table.insert(Events,h.Running:connect(onRunning))table.insert(Events,h.Jumping:connect(onJumping))table.insert(Events,h.Climbing:connect(onClimbing))table.insert(Events,h.GettingUp:connect(onGettingUp))table.insert(Events,h.FreeFalling:connect(onFreeFall))table.insert(Events,h.FallingDown:connect(onFallingDown))table.insert(Events,h.Seated:connect(onSeated))table.insert(Events,h.PlatformStanding:connect(onPlatformStanding))table.insert(Events,h.Swimming:connect(onSwimming))table.insert(Events, game:GetService("Players").LocalPlayer.Chatted:Connect(function(aa)local ab=""if aa=="/e dance"then ab=q[math.random(1,#q)]elseif string.sub(aa,1,3)=="/e "then ab=string.sub(aa,4)elseif string.sub(aa,1,7)=="/emote "then ab=string.sub(aa,8)end;if i=="Standing"and r[ab]~=nil then playAnimation(ab,0.1,h)end end))playAnimation("idle",0.1,h)i="Standing"table.insert(Events,game:GetService("RunService").Stepped:Connect(function()local u,a2=wait(0.1)move(a2)end))
end
do -- [[ Checking ]] --
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	if Player.Character.Name == "GelatekReanimate" then
		Notification("Error!", "Reanimate Is Already Running!", 3)
		return nil
	end
	if Player.Character:FindFirstChildWhichIsA("Humanoid").Health == 0 then
		Notification("Error!", "You are currently dead, wait until you will respawn.", 3)
		return nil
	end
	if not TestService:FindFirstChild("GelatekReanimateData") then
		local Folder = Instance.new("Folder")
		Folder.Name = "GelatekReanimateData"
		local FakeRig = Instance.new("Model"); do
			local Limbs = {}
			local Attachments = {}
			local function CreateJoint(Name,Part0,Part1,C0,C1)
				local Joint = Instance.new("Motor6D")
				Joint.Name = Name
				Joint.Part0 = Part0
				Joint.Part1 = Part1
				Joint.C0 = C0
				Joint.C1 = C1
				Joint.Parent = Part0
			end

			for i = 0,18 do
				local Attachment = Instance.new("Attachment")
				Attachment.Axis = Vector3.new(1,0,0)
				Attachment.SecondaryAxis = Vector3.new(0,1,0)
				table.insert(Attachments, Attachment)
			end
			for i = 0,3 do
				local Limb = Instance.new("Part")
				Limb.Size = Vector3.new(1, 2, 1)
				Limb.BottomSurface = Enum.SurfaceType.Smooth
				Limb.FormFactor = Enum.FormFactor.Symmetric
				Limb.Locked = true
				Limb.CanCollide = false
				Limb.Parent = FakeRig
				table.insert(Limbs, Limb)
			end

			Limbs[1].Name = "Right Arm"
			Limbs[2].Name = "Left Arm"
			Limbs[3].Name = "Right Leg"
			Limbs[4].Name = "Left Leg"

			local Head = Instance.new("Part"); do
				Head.Size = Vector3.new(2,1,1)
				Head.TopSurface = Enum.SurfaceType.Smooth
				Head.FormFactor = Enum.FormFactor.Symmetric
				Head.Locked = true
				Head.CanCollide = false
				Head.Name = "Head"
				Head.Parent = FakeRig
			end
			local Torso = Instance.new("Part"); do
				Torso.Size = Vector3.new(2, 2, 1)
				Torso.BottomSurface = Enum.SurfaceType.Smooth
				Torso.FormFactor = Enum.FormFactor.Symmetric
				Torso.Locked = true
				Torso.CanCollide = false
				Torso.Name = "Torso"
				Torso.Parent = FakeRig
			end
			local Root = Torso:Clone(); do
				Root.Transparency = 1
				Root.Name = "HumanoidRootPart"
				Root.Parent = FakeRig
			end

			CreateJoint("Neck", Torso, Head, CFrame.new(0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0), CFrame.new(0, -0.5, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0))
			CreateJoint("RootJoint", Root, Torso, CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0), CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0))
			CreateJoint("Right Shoulder", Torso, Limbs[1], CFrame.new(1, 0.5, 0, 0, 0, 1, 0, 1, -0, -1, 0, 0), CFrame.new(-0.5, 0.5, 0, 0, 0, 1, 0, 1, -0, -1, 0, 0))
			CreateJoint("Left Shoulder", Torso, Limbs[2], CFrame.new(-1, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0), CFrame.new(0.5, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0))
			CreateJoint("Right Hip", Torso, Limbs[3], CFrame.new(1, -1, 0, 0, 0, 1, 0, 1, -0, -1, 0, 0), CFrame.new(0.5, 1, 0, 0, 0, 1, 0, 1, -0, -1, 0, 0))
			CreateJoint("Left Hip", Torso, Limbs[4], CFrame.new(-1, -1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0), CFrame.new(-0.5, 1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0))

			local Humanoid = Instance.new("Humanoid"); do
				Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
				Humanoid.Parent = FakeRig
			end
			local Animator = Instance.new("Animator"); do
				Animator.Parent = Humanoid
			end
			local HumanoidDescription = Instance.new("HumanoidDescription"); do
				HumanoidDescription.Parent = Humanoid
			end
			local HeadMesh = Instance.new("SpecialMesh") do
				HeadMesh.Scale = Vector3.new(1.25, 1.25, 1.25)
				HeadMesh.Parent = Head
			end
			local Face = Instance.new("Decal"); do
				Face.Name = "face"
				Face.Texture = "rbxassetid://158044781"
				Face.Parent = Head
			end
			local Animate = Instance.new("LocalScript"); do
				Animate.Name = "Animate" -- Template placeholder only
				Animate.Disabled = true
				Animate.Parent = FakeRig
			end
			local Health = Instance.new("Script"); do -- not neccessary to fill
				Health.Name = "Health"
				Health.Parent = FakeRig
			end
			FakeRig.Name = "Rig"
			FakeRig.PrimaryPart = Root
			FakeRig.Parent = Folder
			-- Attachments (Oh Boy..)
			Attachments[1].Name = "FaceCenterAttachment"
			Attachments[1].Position = Vector3.new(0, 0, 0)
			
			Attachments[2].Name = "FaceFrontAttachment"
			Attachments[2].Position = Vector3.new(0, 0, -0.6)
			
			Attachments[3].Name = "HairAttachment"	
			Attachments[3].Position = Vector3.new(0, 0.6, 0)
			
			Attachments[4].Name = "HatAttachment"
			Attachments[4].Position = Vector3.new(0, 0.6, 0)
			
			Attachments[5].Name = "RootAttachment"
			Attachments[5].Position = Vector3.new(0, 0, 0)
			
			Attachments[6].Name = "RightGripAttachment"
			Attachments[6].Position = Vector3.new(0, -1, 0)
			
			Attachments[7].Name = "RightShoulderAttachment"
			Attachments[7].Position = Vector3.new(0, 1, 0)
			
			Attachments[8].Name = "LeftGripAttachment"
			Attachments[8].Position = Vector3.new(0, -1, 0)
			
			Attachments[9].Name = "LeftShoulderAttachment"
			Attachments[9].Position = Vector3.new(0, 1, 0)
			
			Attachments[10].Name = "RightFootAttachment"
			Attachments[10].Position = Vector3.new(0, -1, 0)
			
			Attachments[11].Name = "LeftFootAttachment"
			Attachments[11].Position = Vector3.new(0, -1, 0)
			
			Attachments[12].Name = "BodyBackAttachment"
			Attachments[12].Position = Vector3.new(0, 0, 0.5)
			
			Attachments[13].Name = "BodyFrontAttachment"
			Attachments[13].Position = Vector3.new(0, 0, -0.5)
			
			Attachments[14].Name = "LeftCollarAttachment"
			Attachments[14].Position = Vector3.new(-1, 1, 0)
			
			Attachments[15].Name = "NeckAttachment"
			Attachments[15].Position = Vector3.new(0, 1, 0)
			
			Attachments[16].Name = "RightCollarAttachment"
			Attachments[16].Position = Vector3.new(1, 1, 0)
			
			Attachments[17].Name = "WaistBackAttachment"
			Attachments[17].Position = Vector3.new(0, -1, 0.5)
			
			Attachments[18].Name = "WaistCenterAttachment"
			Attachments[18].Position = Vector3.new(0, -1, 0)
			
			Attachments[19].Name = "WaistFrontAttachment"
			Attachments[19].Position = Vector3.new(0, -1, -0.5)
	

			Attachments[1].Parent = Head
			Attachments[2].Parent = Head
			Attachments[3].Parent = Head
			Attachments[4].Parent = Head

			Attachments[5].Parent = Root

			Attachments[6].Parent = Limbs[1]
			Attachments[7].Parent = Limbs[1]

			Attachments[8].Parent = Limbs[2]
			Attachments[9].Parent = Limbs[2]

			Attachments[10].Parent = Limbs[3]

			Attachments[11].Parent = Limbs[4]

			for i = 0,7 do
				Attachments[12 + i].Parent = Torso
			end
		end
		local R6FakeHat = Instance.new("Accessory"); do
			R6FakeHat.Name = "R6FakeHat"
			local Handle = Instance.new("Part")
			Handle.Name = "Handle"
			Handle.Transparency = 0.5
			Handle.Size = Vector3.new(2,1,1)
			Handle.Parent = R6FakeHat
		end
		local R15FakeHat = Instance.new("Accessory"); do
			R15FakeHat.Name = "R15FakeHat"
			local Handle = Instance.new("Part")
			Handle.Name = "Handle"
			Handle.Size = Vector3.new(1,1,1)
			Handle.Transparency = 0.5
			Handle.Color = Color3.fromRGB(163, 162, 165)
			local SpecialMesh = Instance.new("SpecialMesh")
			SpecialMesh.MeshId = "rbxassetid://5972856435"
			SpecialMesh.Parent = Handle
			Handle.Parent = R15FakeHat
		end
		R15FakeHat.Parent = Folder
		R6FakeHat.Parent = Folder
		FakeRig.Parent = Folder
		Folder.Parent = TestService
	end
end
Global.PartDisconnected = false
-- [[ Start ]] --
local Character = Player["Character"] or Player.CharacterAdded:Wait()
local Humanoid = Character:FindFirstChildWhichIsA("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")
local CharacterDescendants = Character:GetDescendants()
local CharacterChildren = Character:GetChildren()
local CameraCFrame = workspace.CurrentCamera.CFrame
local FakeHats = Instance.new("Folder"); do
	FakeHats.Name = "FakeHats"
	FakeHats.Parent = Character
end
local RigType = Humanoid.RigType.Name
local UhhhhhhTBZOwnershipParts={}
if RigType=="R15" and not IsPermaDeath then
    -- Capture references before the optional bullet mode renames a body part.
    for _,Name in ipairs({"HumanoidRootPart","LowerTorso","UpperTorso","Head",
        "LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand",
        "LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"}) do
        table.insert(UhhhhhhTBZOwnershipParts,{Name=Name,Part=Character:FindFirstChild(Name)})
    end
end
Global.RealChar = Character
-- The avatar clone callback scopes and restores Archivable.
if Character:FindFirstChild("Animate") then -- [[ Disable Animations ]] --
	Character:FindFirstChild("Animate").Disabled = true
	for _, Track in next, Humanoid:GetPlayingAnimationTracks() do
		Track:Stop();
	end
end
if IsTorsoFling == false then
	Humanoid:ChangeState("Physics")
end
do -- [[ Tweaks ]] --
	if DisableTweaks == false then
		Player.ReplicationFocus = workspace
		settings()["Physics"].PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Disabled
		settings()["Physics"].AllowSleep = false
		settings()["Physics"].ForceCSGv2 = false
		settings()["Physics"].DisableCSGv2 = true
		settings()["Physics"].UseCSGv2 = false
		sethiddenproperty(workspace, "PhysicsSteppingMethod", Enum.PhysicsSteppingMethod.Fixed)
		sethiddenproperty(workspace, "InterpolationThrottling", Enum.InterpolationThrottlingMode.Disabled)
	end
end

local FakeRig, UhhhhhhTBZClonedTargets; do -- [[ Rig Maker ]] --
	local PreservedController = Global.UhhhhhhTBZGelatekPreservedController
	Global.UhhhhhhTBZGelatekPreservedController = nil
	local PreservedHumanoid = typeof(PreservedController) == "Instance"
		and PreservedController:IsA("Model")
		and PreservedController:FindFirstChildOfClass("Humanoid")
	local ExpectedControllerRig = RigType == "R15" and R15ToR6 == false and "R15" or "R6"
	local ReusedController = PreservedHumanoid
		and PreservedHumanoid.RigType.Name == ExpectedControllerRig
		and PreservedHumanoid.Health > 0
		and PreservedController.Parent ~= nil
		and PreservedController:FindFirstChild("HumanoidRootPart") ~= nil
	if not ReusedController and typeof(PreservedController) == "Instance" and PreservedController.Parent then
		PreservedController:Destroy()
	end
	if ReusedController then
		FakeRig = PreservedController
		FakeRig.Name = "GelatekReanimate"
		local ControllerAnimate = FakeRig:FindFirstChild("Animate")
		if ControllerAnimate and ControllerAnimate:IsA("LocalScript") then
			-- The generated template script is empty. Uhhhhhh owns controller
			-- animation, and Gelatek's optional classic animator is a Lua closure.
			ControllerAnimate:Destroy()
		end
		UhhhhhhTBZOwnController(FakeRig)
		FakeRig.Parent = workspace
	elseif RigType == "R6" or (RigType == "R15" and R15ToR6 == true) then
		local TemplateRig = TestService.GelatekReanimateData:FindFirstChild("Rig"):Clone()
		if type(Config.CloneController) == "function" then
			FakeRig, UhhhhhhTBZClonedTargets = Config.CloneController(Character, TemplateRig, RigType == "R6")
			TemplateRig:Destroy()
		else
			FakeRig = TemplateRig
		end
		FakeRig.Name = "GelatekReanimate"
		for Index, Misc in ipairs(FakeRig:GetDescendants()) do
			if Misc:IsA("BasePart") or Misc:IsA("Decal") then
				Misc.Transparency = 1
			end
		end
		local ControllerAnimate = FakeRig:FindFirstChild("Animate")
		if ControllerAnimate and ControllerAnimate:IsA("LocalScript") then
			-- The generated template script is empty. Uhhhhhh owns controller
			-- animation, and Gelatek's optional classic animator is a Lua closure.
			ControllerAnimate:Destroy()
		end
		UhhhhhhTBZOwnController(FakeRig)
		FakeRig.Parent = workspace
	else
		local TemplateRig = TestService.GelatekReanimateData:FindFirstChild("Rig"):Clone()
		if type(Config.CloneController) == "function" then
			FakeRig, UhhhhhhTBZClonedTargets = Config.CloneController(Character, TemplateRig, true)
		else
			FakeRig = Character:Clone()
		end
		TemplateRig:Destroy()
		FakeRig.Name = "GelatekReanimate"
		FakeRig:FindFirstChildWhichIsA("Humanoid").DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		local ControllerAnimate = FakeRig:FindFirstChild("Animate")
		if ControllerAnimate and ControllerAnimate:IsA("LocalScript") then
			-- The generated template script is empty. Uhhhhhh owns controller
			-- animation, and Gelatek's optional classic animator is a Lua closure.
			ControllerAnimate:Destroy()
		end
		UhhhhhhTBZOwnController(FakeRig)
		FakeRig.Parent = workspace
	end
	if not ReusedController then
		-- Build exactly like a manual reanimation at the fresh Roblox spawn.
		-- The bridge returns the finished controller to its persistent tracker
		-- only after Gelatek signals that assignment is complete.
		FakeRig.HumanoidRootPart.CFrame = RootPart.CFrame
	end
end
local FakeHum = FakeRig:FindFirstChildOfClass("Humanoid")
-- The cloned avatar may come from a Physics/Dead follower. Initialize its
-- independent locomotion once, after the controller enters Workspace.
FakeHum.EvaluateStateMachine = true
FakeHum.PlatformStand, FakeHum.Sit, FakeHum.Jump = false, false, false
FakeHum.AutoRotate = true
FakeHum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
FakeHum:ChangeState(Enum.HumanoidStateType.Running)
do -- OKAY: giu va cham cho rig va keo len neu roi void
	local rigRoot = FakeRig:WaitForChild("HumanoidRootPart")
	rigRoot.Anchored = false
	local safe = rigRoot.CFrame
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local function solid()
		if not FakeRig or not rigRoot.Parent then return end
		for _, name in ipairs({"HumanoidRootPart", "Torso", "Head"}) do
			local p = FakeRig:FindFirstChild(name)
			if p and p:IsA("BasePart") then p.CanCollide = true end
		end
	end
	table.insert(Events, RunService.Stepped:Connect(solid))
	table.insert(Events, RunService.PreSimulation:Connect(solid))
	table.insert(Events, RunService.PostSimulation:Connect(function()
		if not FakeRig or not rigRoot.Parent then return end
		params.FilterDescendantsInstances = {FakeRig, Character}
		local pos = rigRoot.Position
		local hit = workspace:Raycast(pos, Vector3.new(0, -6, 0), params)
		if hit and hit.Normal.Y > 0.7 then
			safe = rigRoot.CFrame
			-- than lun xuong mat san thi nang len (R6 dung cao 3 stud)
			if pos.Y - hit.Position.Y < 2.4 and FakeHum:GetState() ~= Enum.HumanoidStateType.Physics then
				rigRoot.CFrame = rigRoot.CFrame + Vector3.new(0, 3 - (pos.Y - hit.Position.Y), 0)
				rigRoot.AssemblyLinearVelocity = Vector3.zero
			end
		elseif pos.Y < safe.Position.Y - 60 or pos.Y < workspace.FallenPartsDestroyHeight + 80 then
			rigRoot.CFrame = safe + Vector3.new(0, 4, 0)
			rigRoot.AssemblyLinearVelocity = Vector3.zero
		end
	end))
end
Character.Parent = workspace -- keep the physical shell outside the scalable controller
local UhhhhhhTBZAccessoryTargets = UhhhhhhTBZClonedTargets or {}
Global.UhhhhhhTBZGelatekAccessoryTargets = UhhhhhhTBZAccessoryTargets
local UhhhhhhTBZAccessoryTargetFolder = Instance.new("Folder")
UhhhhhhTBZAccessoryTargetFolder.Name = "GelatekAccessoryTargets"
UhhhhhhTBZAccessoryTargetFolder.Parent = workspace
Global.UhhhhhhTBZGelatekAccessoryTargetFolder = UhhhhhhTBZAccessoryTargetFolder
do --[[ Rename Hats (By Mizt) / AccessoryWeld Recreation (Fix Offsets) ]] --
	local HatsNames = {}
	for Index, Accessory in ipairs(CharacterDescendants) do
		if Accessory:IsA("Accessory") then
			if HatsNames[Accessory.Name] then
				if HatsNames[Accessory.Name] == "Unknown" then
					HatsNames[Accessory.Name] = {}
				end
				table.insert(HatsNames[Accessory.Name], Accessory)
			else
				HatsNames[Accessory.Name] = "Unknown"
			end	
		end
	end
	for _, Tables in pairs(HatsNames) do
		if type(Tables) == "table" then
			local Number = 1
			for Index2, Names in ipairs(Tables) do
				Names.Name = Names.Name .. Number
				Number = Number + 1
			end
		end
	end
	table.clear(HatsNames)
	---------------------------------------------------
	for _, ExistingProxy in pairs(FakeRig:GetChildren()) do
		if ExistingProxy:IsA("Accessory") and (
			ExistingProxy:GetAttribute("_UhhhhhhGelatekProxyAccessory") == true
			or ExistingProxy:GetAttribute("__TailAnimFake") == true
		) then
			ExistingProxy:Destroy()
		end
	end
	if not UhhhhhhTBZClonedTargets and type(Config.CloneAccessoryTargets) == "function" then
		for Original, Proxy in pairs(Config.CloneAccessoryTargets(Character, FakeRig)) do
			UhhhhhhTBZAccessoryTargets[Original] = Proxy
		end
	end
	for _, v in pairs(Character:GetChildren()) do
		if v:IsA("Accessory") and v:FindFirstChild("Handle") then
			local FakeHats1 = UhhhhhhTBZAccessoryTargets[v] or v:Clone()
			FakeHats1.Name = v.Name
			FakeHats1:SetAttribute("_UhhhhhhGelatekProxyAccessory", true)
			FakeHats1:SetAttribute("_UhhhhhhGelatekSourceName", v.Name)
			for _, ProxyPart in pairs(FakeHats1:GetDescendants()) do
				if ProxyPart.Name == "OwnershipCheck" then
				ProxyPart:Destroy()
			elseif ProxyPart:IsA("BasePart") then
					ProxyPart.Transparency = 1
					ProxyPart.LocalTransparencyModifier = 0
					ProxyPart.Anchored = false
					ProxyPart.CanCollide = false
					ProxyPart.CanQuery = false
					ProxyPart.CanTouch = false
					ProxyPart.CastShadow = false
					ProxyPart.Massless = true
				end
			end
			if not UhhhhhhTBZAccessoryTargets[v] then ReCreateWelds(FakeRig, FakeHats1) end
			-- Keep the proxy as a direct Character child. Accessory scripts normally
			-- enumerate Player.Character:GetChildren(), then animate its weld/handle.
			-- The proxy remains invisible and nonphysical; Gelatek maps the original
			-- server accessory handle to this controller-owned animation target.
			FakeHats1.Parent = FakeRig
			UhhhhhhTBZAccessoryTargets[v] = FakeHats1
		end
	end
end
local FakeRigDescendants = FakeRig:GetDescendants()
Global.UhhhhhhTBZGelatekPhysicalRoot = RootPart
Global.UhhhhhhTBZGelatekControllerRoot = FakeRig:FindFirstChild("HumanoidRootPart")
Global.UhhhhhhTBZGelatekPauseOwnershipSupport=function()
    if Global.UhhhhhhTBZGelatekRunToken==UhhhhhhTBZRunToken then UhhhhhhTBZPauseOwnershipClaims() end
end
local function FollowPhysicalRoot(Position)
	if Global.UhhhhhhTBZGelatekFlingActive then
		return
	end
	local ControllerRoot=FakeRig and FakeRig:FindFirstChild("HumanoidRootPart")
	if not RootPart or not RootPart.Parent or not ControllerRoot then return end
	local Assembly=RootPart.AssemblyRootPart
	for _,Name in ipairs({"Torso","UpperTorso","LowerTorso","Head"}) do
		local Part=Character:FindFirstChild(Name)
		if Part and Assembly and Part.AssemblyRootPart==Assembly then return end
	end
	-- The independent physical root follows the locomotion root in both modes.
	-- A torso pose or its previous-frame physics result cannot feed back into it.
	CFrameAlign(RootPart,ControllerRoot)
end

-- Bullet System
local BulletHatInfo
local BulletPartInfo
local CollideFlingPart
local ExtraThing	
do
	local OldNetworkMarker = workspace:FindFirstChild("GELATEKOWNERSHIP")
	if OldNetworkMarker then
		OldNetworkMarker:Destroy()
	end
	local Network = Instance.new("Folder")
	Network.Name = "GELATEKOWNERSHIP"
	Network.Parent = workspace
	table.insert(Events, game:GetService("RunService").Stepped:Connect(function()
		if Global.UhhhhhhTBZGelatekRunToken == nil or Global.Stopped == true then
			return
		end
		pcall(sethiddenproperty, Player, "MaximumSimulationRadius", 10000000*2)
		pcall(sethiddenproperty, Player, "SimulationRadius", 10000000*2)
	end))
end
do --[[ Bullet/TorsoFling Checking ]]--
	if IsBulletEnabled == true and RigType == "R6" and IsPermaDeath == false then
		if not Character:FindFirstChild("Robloxclassicred") then -- [[ Hat Check ]] -- 
			local FakeHat = TestService:FindFirstChild("GelatekReanimateData"):FindFirstChild("R6FakeHat"):Clone()
			FakeHat.Parent = Character
			BulletHatInfo = {FakeHat, FakeRig:FindFirstChild("Left Arm"), CFrame.Angles(0,0,math.rad(90)), CFrame.new(), Vector3.new(), Vector3.new(0, 0, 90)}
		else
			BulletHatInfo = {Character:FindFirstChild("Robloxclassicred"), FakeRig:FindFirstChild("Left Arm"), CFrame.Angles(0,0,math.rad(90)), Vector3.new(), Vector3.new()}
		end
		BulletPartInfo = {Character:FindFirstChild("Left Arm"), FakeRig:FindFirstChild("Left Arm")}
	elseif IsBulletEnabled == true and RigType == "R6" and IsPermaDeath == true then
		BulletPartInfo = {Character:FindFirstChild("HumanoidRootPart"), FakeRig:FindFirstChild("HumanoidRootPart"), CFrame.new(), Vector3.new(), Vector3.new(), "yes"}
	elseif IsBulletEnabled == true and RigType == "R15" then
		local funnyoffseto = {0, 0}
		if R15ToR6 == true then
			funnyoffseto = {0.5, -0.5}
		end
		if not Character:FindFirstChild("SniperShoulderL") then -- [[ Hat Check ]] -- 
			local FakeHat = TestService:FindFirstChild("GelatekReanimateData"):FindFirstChild("R15FakeHat"):Clone()
			FakeHat.Parent = Character
			BulletHatInfo = {FakeHat, FakeRig:FindFirstChild("Left Arm") or FakeRig:FindFirstChild("LeftUpperArm"), CFrame.new(0, funnyoffseto[1], 0), Vector3.new(0, funnyoffseto[2], 0), Vector3.new()}
		else
			BulletHatInfo = {Character:FindFirstChild("SniperShoulderL"), FakeRig:FindFirstChild("Left Arm") or FakeRig:FindFirstChild("LeftUpperArm"), CFrame.new(0, funnyoffseto[1], 0), Vector3.new(0, funnyoffseto[2], 0), Vector3.new()}
		end
		if R15ToR6 == true then
			BulletPartInfo = {Character:FindFirstChild("LeftUpperArm"), FakeRig:FindFirstChild("Left Arm") or FakeRig:FindFirstChild("LeftUpperArm"), CFrame.new(0, 0.4085, 0), Vector3.new(0, -0.4085, 0), Vector3.new()}	
		else
			BulletPartInfo = {Character:FindFirstChild("LeftUpperArm"), FakeRig:FindFirstChild("Left Arm") or FakeRig:FindFirstChild("LeftUpperArm"), CFrame.new(0, 0, 0), Vector3.new(0, -0, 0), Vector3.new()}	
		end
	end
	if IsTorsoFling == true then
		CollideFlingPart = Character:FindFirstChild("Torso") or Character:FindFirstChild("UpperTorso")
		local Highlight = Instance.new("SelectionBox")
		Highlight.Adornee = CollideFlingPart
		Highlight.Name = "BulletHightlight"
		Highlight.Parent = CollideFlingPart 
		task.spawn(function()
			task.wait(1)
			if CollideFlingPart:FindFirstChild("AntiRotation") then
				CollideFlingPart:FindFirstChild("AntiRotation")
			end
		end)
		if RigType == "R6" then
			CollideFlingInfo = {CollideFlingPart, FakeRig:FindFirstChild("Torso"), CFrame.new()}
		elseif RigType == "R15" and R15ToR6 == true then
			CollideFlingInfo = {CollideFlingPart, FakeRig:FindFirstChild("Torso"), CFrame.new(0, 0.194, 0)}
		elseif RigType == "R15" and R15ToR6 == false then
			CollideFlingInfo = {CollideFlingPart, FakeRig:FindFirstChild("UpperTorso"), CFrame.new()}
		end
	else
		CollideFlingInfo = nil
		CollideFlingPart = nil
	end
	if BulletPartInfo then
		local Highlight = Instance.new("SelectionBox")
		Highlight.Adornee = BulletPartInfo[1]
		Highlight.Name = "BulletHightlight"
		Highlight.LineThickness = 0.05
		if BulletPartInfo[1].Name == "HumanoidRootPart" then
			Highlight.Transparency = 0.75
		end
		BulletPartInfo[1].Name = 'Bullet'
		BulletPartInfo[1].Transparency = 0.5
		Highlight.Parent = BulletPartInfo[1]
	end
end

-- The physical shell stays at its spawn pose; followers align after joint teardown.

local Offsets --[[ Offsets For R15 ]] --
if RigType == "R15" then
	Offsets = {
		["UpperTorso"] = {FakeRig:FindFirstChild("Torso"), CFrame.new(0, 0.194, 0), Vector3.new(0, -0.194, 0)},
		["LowerTorso"] = {FakeRig:FindFirstChild("Torso"), CFrame.new(0, -0.79, 0), Vector3.new(0, 0.79, 0)},

		["RightUpperArm"] = {FakeRig:FindFirstChild("Right Arm"), CFrame.new(0, 0.4085, 0), Vector3.new(0, -0.4085, 0)},
		["RightLowerArm"] = {FakeRig:FindFirstChild("Right Arm"), CFrame.new(0, -0.184, 0), Vector3.new(0, 0.184, 0)},
		["RightHand"] = {FakeRig:FindFirstChild("Right Arm"), CFrame.new(0, -0.83, 0), Vector3.new(0, 0.83, 0)},

		["LeftUpperArm"] = {FakeRig:FindFirstChild("Left Arm"), CFrame.new(0, 0.4085, 0), Vector3.new(0, -0.4085, 0)},
		["LeftLowerArm"] = {FakeRig:FindFirstChild("Left Arm"), CFrame.new(0, -0.184, 0), Vector3.new(0, 0.184, 0)},
		["LeftHand"] = {FakeRig:FindFirstChild("Left Arm"), CFrame.new(0, -0.83, 0), Vector3.new(0, 0.83, 0)},

		["RightUpperLeg"] = {FakeRig:FindFirstChild("Right Leg"), CFrame.new(0, 0.575, 0), Vector3.new(0, -0.575, 0)},
		["RightLowerLeg"] = {FakeRig:FindFirstChild("Right Leg"), CFrame.new(0, -0.199, 0), Vector3.new(0, 0.199, 0)},
		["RightFoot"] = {FakeRig:FindFirstChild("Right Leg"), CFrame.new(0, -0.849, 0), Vector3.new(0, 0.849, 0)},

		["LeftUpperLeg"] = {FakeRig:FindFirstChild("Left Leg"), CFrame.new(0, 0.575, 0), Vector3.new(0, -0.575, 0)},
		["LeftLowerLeg"] = {FakeRig:FindFirstChild("Left Leg"), CFrame.new(0, -0.199, 0), Vector3.new(0, 0.199, 0)},
		["LeftFoot"] = {FakeRig:FindFirstChild("Left Leg"), CFrame.new(0, -0.849, 0), Vector3.new(0, 0.849, 0)}
	}
elseif RigType == "R6" then
	Offsets = {
		["Torso"] = {FakeRig:FindFirstChild("Torso"), CFrame.new()},
		["Right Arm"] = {FakeRig:FindFirstChild("Right Arm"), CFrame.new()},
		["Left Arm"] = {FakeRig:FindFirstChild("Left Arm"), CFrame.new()},
		["Right Leg"] = {FakeRig:FindFirstChild("Right Leg"), CFrame.new()},
		["Left Leg"] = {FakeRig:FindFirstChild("Left Leg"), CFrame.new()},
	}
end

-- Every R15 segment shares the same layout as accessory anchors/recovery.
if RigType == "R15" and R15ToR6 == true and type(Config.BuildBodyTargets) == "function" then
	Offsets=Config.BuildBodyTargets(FakeRig)
end

if IsPermaDeath == true then
	task.spawn(function()
		Global.UhhhhhhTBZGelatekPermaError = nil
		local PermaOk, PermaReason = xpcall(function()
			FakeHum.BreakJointsOnDeath = false
			pcall(game:GetService("StarterGui").SetCore, game:GetService("StarterGui"), "ResetButtonCallback", false)
			-- Begin the Neck handoff immediately; reset watchdogs must
			-- never be responsible for eventually activating head transport.
			if not UhhhhhhTBZRunActive() then
				return
			end
			local Head = Character:FindFirstChild("Head")
			local TargetHead = FakeRig and FakeRig:FindFirstChild("Head")
			assert(Head and Head:IsA("BasePart"), "physical Head disappeared before the PD break")
			assert(TargetHead and TargetHead:IsA("BasePart"), "controller Head is missing")
			-- Break only the character Neck. Head:BreakJoints() also destroys
			-- AccessoryWelds, turning every hat into a separate ownership-dependent
			-- assembly that eventually falls into the void.
			Humanoid.BreakJointsOnDeath = false
			for _, Joint in ipairs(Character:GetDescendants()) do
				if Joint:IsA("JointInstance") or Joint:IsA("Constraint") then
					local Part0, Part1 = UhhhhhhTBZJointParts(Joint)
					local Other = Part0 == Head and Part1
						or Part1 == Head and Part0
					if Other
						and Other.Parent == Character
						and (Other.Name == "Torso" or Other.Name == "UpperTorso")
						and not (RigType=="R15" and type(Config.KeepR15GroupJoint)=="function"
							and Config.KeepR15GroupJoint(Joint,Part0,Part1))
					then
						Joint:Destroy()
					end
				end
			end
			if Config.ManagedHeadFollower ~= true then
				Head.CFrame = TargetHead.CFrame
				Head.AssemblyLinearVelocity = Vector3.zero
				Head.AssemblyAngularVelocity = Vector3.zero
			end
			Offsets["Head"] = {TargetHead, CFrame.new()}
			local Transport = Global.UhhhhhhTBZGelatekPDHeadTransport
			if type(Transport) == "function" then pcall(Transport, Head, TargetHead, Velocity) end
			if AlignReanimate == true and Config.ManagedHeadFollower ~= true then
				Align(Head, TargetHead)
			end
			Global.UhhhhhhTBZGelatekPermaReady = true
		end, debug.traceback)
		pcall(game:GetService("StarterGui").SetCore, game:GetService("StarterGui"), "ResetButtonCallback", true)
		if not PermaOk then
			Global.UhhhhhhTBZGelatekPermaError = tostring(PermaReason)
			warn("Gelatek permanent death failed: " .. tostring(PermaReason))
		elseif Global.UhhhhhhTBZGelatekPermaReady then
			warn("Godmoded in: " .. string.sub(tostring(tick()-Speed),1,string.find(tostring(tick()-Speed),".")+5))
		end
	end)
end


do -- [[ Boosting Tweaks/Claims ]] --
	for _, v in pairs(CharacterDescendants) do
		if v:IsA("BasePart") then
			-- No per-part impulses into the still-connected avatar assembly.
			local UhhhhhhCurrentAngleChain =
				Config.CurrentAngleBodyChain == true and IsPermaDeath == false
			local UhhhhhhCurrentAngleHeadOnly =
				Config.CurrentAngleHeadOnly == true and IsPermaDeath == false
			local UhhhhhhConnectedNonPDHead =
				(UhhhhhhCurrentAngleChain or UhhhhhhCurrentAngleHeadOnly)
				and v.Name == "Head"
			local UhhhhhhConnectedNonPDRoot =
				UhhhhhhCurrentAngleChain and v.Name == "HumanoidRootPart"
			local UhhhhhhConnectedNonPDLowerTorso =
				UhhhhhhCurrentAngleChain and v.Name == "LowerTorso"
			local UhhhhhhConnectedNonPDTorso =
				(UhhhhhhCurrentAngleChain or UhhhhhhCurrentAngleHeadOnly) and (
					v.Name == "Torso"
					or v.Name == "UpperTorso"
				)
			local UhhhhhhAccessory = v:FindFirstAncestorOfClass("Accessory")
			local UhhhhhhAccessoryWeld = UhhhhhhAccessory
				and v:FindFirstChild("AccessoryWeld")
			local UhhhhhhWeldedAccessoryHandle = BreakAccessoryWelds ~= true
				and UhhhhhhAccessoryWeld ~= nil
				and UhhhhhhAccessoryWeld.Enabled ~= false
			local UhhhhhhManagedHead = Config.ManagedHeadFollower == true and v.Name == "Head"
			local UhhhhhhConnectedBodyChainPart =
				UhhhhhhConnectedNonPDHead
				or UhhhhhhConnectedNonPDRoot
				or UhhhhhhConnectedNonPDLowerTorso
				or UhhhhhhConnectedNonPDTorso

			if UhhhhhhWeldedAccessoryHandle then
				v.RootPriority = -127
				v.Massless = true
			elseif UhhhhhhConnectedNonPDRoot then
				v.RootPriority = 127
				v.Massless = false
				v.CustomPhysicalProperties = nil
			elseif UhhhhhhConnectedNonPDHead then
				v.RootPriority = -127
				v.Massless = true
				if HubMode == false then
					v.CustomPhysicalProperties = PhysicalProperties.new(0,0,0,0,0)
				end
			elseif UhhhhhhConnectedNonPDTorso
				or UhhhhhhConnectedNonPDLowerTorso
			then
				v.RootPriority = UhhhhhhCurrentAngleHeadOnly and 127 or 0
				v.Massless = not UhhhhhhCurrentAngleHeadOnly
				if HubMode == false then
					v.CustomPhysicalProperties = PhysicalProperties.new(0,0,0,0,0)
				end
			else
				v.RootPriority = 127
				if HubMode == false then
					v.CustomPhysicalProperties = PhysicalProperties.new(0,0,0,0,0)
					v.Massless = true
				end
			end

			if RigType=="R15" and type(Config.ConfigureR15Part)=="function" then Config.ConfigureR15Part(v,Character) end
			if false -- core support never allocates generic chase movers
				and not UhhhhhhWeldedAccessoryHandle
				and not UhhhhhhManagedHead
				and (
					UhhhhhhConnectedNonPDRoot
					or not UhhhhhhConnectedBodyChainPart
				)
			then -- causes weird ass movement
				local UhhhhhhPDHeadOrTorso = IsPermaDeath == true
					and (v.Name == "Head" or v.Name == "Torso"
						or v.Name == "UpperTorso" or v.Name == "LowerTorso")
				-- Pose-driven PD head/torso must not also be held at zero spin
				-- by infinite torque. Preserve the original arm/leg stabilizers.
				if not UhhhhhhConnectedNonPDRoot and not UhhhhhhPDHeadOrTorso then
					local ABV = Instance.new("BodyAngularVelocity")
					ABV.P = 1/0
					ABV.MaxTorque = Vector3.new(1/0,1/0,1/0)
					ABV.AngularVelocity = Vector3.new(0,0,0)
					ABV.Name = "AntiRotation"
					ABV.Parent = v
				end
				local BV = Instance.new("BodyVelocity")
				BV.P = 1/0
				BV.MaxForce = Vector3.new(1/0,1/0,1/0)
				BV.Velocity = Vector3.new(0,0,0)
				BV.Name =
					UhhhhhhConnectedNonPDRoot
						and "UhhhhhhRootClaim"
						or "Stabilition"
				BV.Parent = v
				table.insert(BodyVels, BV)
			end
			local HG = Instance.new("SelectionBox")
			HG.Adornee = v
			HG.Name = "OwnershipCheck"
			HG.LineThickness = 0.4
			HG.SurfaceTransparency = 1
			HG.Transparency = 1
			HG.Color3 = Color3.fromRGB(125,240,125)
			HG.Parent = v
		end
	end
	coroutine.wrap(function() --// Delayless Method; Used for root Y cframing.
		while UhhhhhhTBZRunActive() and task.wait(0.05) do
			Root_Offset = Root_Offset * -1
		end
	end)()
end
table.insert(Events, RunService.PreSimulation:Connect(function()
	for _, v in pairs(CharacterDescendants) do -- [[ Detached physical shell ]] --
		if v:IsA("BasePart") and v.Parent then
			v.CanCollide = false
			v.CanQuery = false
			v.CanTouch = false
		end
	end
end))

local UhhhhhhRenderBinding = "Uhhhhhh_GelatekPose_" .. tostring(UhhhhhhTBZRunToken)
local function Death()
	pcall(RunService.UnbindFromRenderStep, RunService, UhhhhhhRenderBinding)
	if not UhhhhhhTBZRunActive() then return end
	if Global.UhhhhhhTBZGelatekDeathRunning == true then return end
	Global.UhhhhhhTBZGelatekDeathRunning = true
	Global.Stopped = true
	if Global.UhhhhhhTBZGelatekRunToken == UhhhhhhTBZRunToken then Global.UhhhhhhTBZGelatekRunToken = nil end
	for _, Object in ipairs(UhhhhhhTBZCreatedObjects) do
		if Object and Object.Parent then pcall(function() Object:Destroy() end) end
	end
	table.clear(UhhhhhhTBZCreatedObjects)
	table.clear(UhhhhhhTBZOwnershipClaims)
	Config.PrimeOwnership=nil
	Global.UhhhhhhTBZGelatekPauseOwnershipSupport=nil
	Global.UhhhhhhTBZGelatekPreservedController = Global.UhhhhhhTBZGelatekPreserveController == true and FakeRig or nil
	if UhhhhhhTBZAccessoryTargetFolder and UhhhhhhTBZAccessoryTargetFolder.Parent then
		UhhhhhhTBZAccessoryTargetFolder:Destroy()
	end
	if UhhhhhhTBZGelatekBodyHideTargetFolder and UhhhhhhTBZGelatekBodyHideTargetFolder.Parent then
		UhhhhhhTBZGelatekBodyHideTargetFolder:Destroy()
	end
	local UhhhhhhRestoreRepRoots = Global.UhhhhhhTBZRestoreRepRoots
	if type(UhhhhhhRestoreRepRoots) == "function" then
		pcall(UhhhhhhRestoreRepRoots)
	end
	Global.UhhhhhhTBZGelatekTorsoWriter = nil
	Global.UhhhhhhTBZRestoreRepRoots = nil
	Global.UhhhhhhTBZGelatekAccessoryTargets = nil
	Global.UhhhhhhTBZGelatekAccessoryWriterActive = nil
	Global.UhhhhhhTBZGelatekAccessoryTargetFolder = nil
	Global.UhhhhhhTBZGelatekBodyHideTargetFolder = nil
	Global.UhhhhhhTBZGelatekPhysicalRoot = nil
	Global.UhhhhhhTBZGelatekControllerRoot = nil
	Global.UhhhhhhTBZGelatekFlingActive = nil
	Character.Parent = workspace
	Player.Character = Character -- restore the exact physical shell, even when two generations share its name
	Humanoid:ChangeState(15)
	-- Retire callbacks before deleting their controller target. This avoids
	-- one more simulation callback indexing a Model whose root was just removed.
	for _, v in pairs(Events) do
		pcall(function() v:Disconnect() end)
	end
	for _, v in pairs(Global.TableOfEvents or {}) do
		pcall(function() v:Disconnect() end)
	end
	if FakeRig and Global.UhhhhhhTBZGelatekPreserveController ~= true then
		FakeRig:Destroy()
	end
	FakeRig = nil
	task.wait(0.15)
	if game:FindFirstChildOfClass("TestService"):FindFirstChild("ScriptCheck") then
		game:FindFirstChildOfClass("TestService"):FindFirstChild("ScriptCheck"):Destroy()
	end
	Global.Stopped = false
	Global.RealChar = nil
end
	
Global.UhhhhhhTBZGelatekStop = Death

local function UhhhhhhTBZBodyStep(dt, UhhhhhhPhase)
	if not UhhhhhhTBZRunActive() then return end
    if Global.UhhhhhhTBZGelatekFollowersPaused and not Config.PrimeOwnership then
        UhhhhhhTBZPauseOwnershipClaims() return
    end
    if Global.UhhhhhhTBZGelatekPDTransitionPending then UhhhhhhTBZPauseOwnershipClaims() return end
    Global.UhhhhhhTBZGelatekPosePhaseId=(Global.UhhhhhhTBZGelatekPosePhaseId or 0)+1
    if Config.CurrentAngleBodyChain == true then FollowPhysicalRoot() end
	-- Reset can finish against the existing physical shell with no CharacterAdded.
	-- Share the promoted config with all native closures in this generation.
	if Config.PermanentDeath == true then IsPermaDeath = true end
	Global.UhhhhhhTBZGelatekRuntimePD = IsPermaDeath
	if UhhhhhhPhase ~= "RenderPose" then
		local Root = FakeRig and FakeRig:FindFirstChild("HumanoidRootPart")
		Velocity = Config.ReadBodyVelocity(Root,Config.NetlessVelocity)
	end
    -- Read Transform after Roblox's animation batch; one pose feeds all limbs.
    if UhhhhhhPhase ~= "PreSimulation" and type(Config.PrepareBodyPose) == "function" then Config.PrepareBodyPose(FakeRig) end
	local UhhhhhhControllerRoot = FakeRig and FakeRig:FindFirstChild("HumanoidRootPart")
	if not UhhhhhhTBZRunActive() or not UhhhhhhControllerRoot then return end
	if Global.UhhhhhhTBZGelatekPermaReady and UhhhhhhControllerRoot.Position.Y <= (Global.UhhhhhhTBZGelatekDestroyHeight or -500) + 70 then
		if TeleportBackWhenVoided == false then
            pcall(function()
                Death()
            end)
		else
			FakeRig:MoveTo(SpawnPoint.Position)
		end
	end
	if Config.ManagedHeadFollower == true
		or (IsPermaDeath == true and Global.UhhhhhhTBZGelatekPermaReady == true) then
		local Transport = Global.UhhhhhhTBZGelatekPDHeadTransport
		local PhysicalHead = Character:FindFirstChild("Head")
		local ControllerHead = FakeRig and FakeRig:FindFirstChild("Head")
		if type(Transport) == "function" and PhysicalHead and ControllerHead then
			pcall(Transport, PhysicalHead, ControllerHead, Velocity, UhhhhhhPhase)
		end
	end
	local function UhhhhhhTBZApplyBodySupport()
		local ManagedHeadRoot
		local Head = Character:FindFirstChild("Head")
		local Ready = Global.UhhhhhhTBZGelatekPDHeadWriterReady
		if Config.ManagedHeadFollower == true
			and Head and Head.Parent and type(Ready) == "function"
		then
			local Ok, Active = pcall(Ready, Head)
			if Ok and Active == true then
				ManagedHeadRoot = Head.AssemblyRootPart or Head
			end
		end
		-- A detached managed Head gets support only from its pose writer.
		-- Do not keep launching it upward when that writer cannot use a target.
		local Allowed = Global.UhhhhhhTBZGelatekHeadFallbackAllowed
		if Config.ManagedHeadFollower == true and Head and type(Allowed) == "function" then
			local Ok, Detached = pcall(Allowed, Head)
			if Ok and Detached == true then ManagedHeadRoot = Head.AssemblyRootPart or Head end
		end
		local Skipped, WrittenRoots = 0, {}
		local function VendorMayWrite(Part)
			if Global.UhhhhhhTBZGelatekFollowersPaused == true and not Config.PrimeOwnership then return false end
			if Global.UhhhhhhTBZGelatekPDTransitionPending == true then return false end
			if Global.UhhhhhhTBZGelatekFlingActive and Part==RootPart then return false end
			if UhhhhhhPhase == "RenderPose" then return false end
			-- Retention starts independently of pose ownership. The September
			-- path kept velocity support alive before its first accepted pose.
			local RetainR15 = RigType=="R15" and not IsPermaDeath and Part.Parent==Character
			if RetainR15 and UhhhhhhPhase~="PreSimulation" then return false end
			local Ok, Owned = pcall(isnetworkowner, Part.AssemblyRootPart or Part)
			if not RetainR15 and (not Ok or Owned~=true) then return false end
			local AccessoryReady = Global.UhhhhhhTBZGelatekAccessoryWriterReady
			if type(AccessoryReady) == "function" and Part:FindFirstAncestorOfClass("Accessory") then
				local Ok, Active = pcall(AccessoryReady, Part)
				if Ok and Active then Skipped = Skipped + 1 return false end
			end
			if ManagedHeadRoot and (Part == Head
				or Part.AssemblyRootPart == ManagedHeadRoot)
			then
				Skipped = Skipped + 1
				return false
			end
			local Root = Part.AssemblyRootPart or Part
			if Root.Anchored or not Root:IsDescendantOf(Character) then return false end
			local Connected=Global.UhhhhhhTBZGelatekConnectedBodyRoot
			if IsPermaDeath and type(Connected)=="function" and Connected(Part) then return false end
			local ControllerRoot=FakeRig and FakeRig:FindFirstChild("HumanoidRootPart")
			if ControllerRoot and ControllerRoot.AssemblyRootPart==Root then return false end
			if WrittenRoots[Root] then return false end
			local Stats = Global.UhhhhhhTBZGelatekAlignStats
			local Pose = Stats and (Stats[Root] or Stats[Part])
			local Age = Pose and Pose.LastPhysicalWriteAt and os.clock()-Pose.LastPhysicalWriteAt
			if not RetainR15 and (not Age or Age<0 or Age>math.max(.25,math.min(dt or 1/60,.5)*2)) then
				-- No recent physical pose: skip support without clamping velocity.
				WrittenRoots[Root]=true
				return false
			end
			WrittenRoots[Root]=true
			return true
		end
		local function ApplySupport(Part,ClearAngular)
			local Root=Part.AssemblyRootPart or Part
			if RigType=="R15" and not IsPermaDeath and Root.Parent==Character then
				local Mover=UhhhhhhTBZOwnershipClaims[Root]
				if not Mover or Mover.Parent~=Root then
					Mover=UhhhhhhTBZTrack(Instance.new("BodyVelocity"))
					Mover.Name="UhhhhhhOwnershipSupport"
					Mover.Parent=Root
					UhhhhhhTBZOwnershipClaims[Root]=Mover
				end
				local Mass=Root.AssemblyMass
				if type(Mass)~="number" or Mass~=Mass or Mass==math.huge then Mass=1 end
				Mass=math.clamp(Mass,.01,1000)
				-- Finite velocity support, not a position/rotation chase force.
				local Limit=Mass*(math.clamp(workspace.Gravity,0,1000)+1000)
				Mover.P=Mass*1000
				-- Compensate gravity without infinite force or an angular lock.
				Mover.Velocity=Velocity+Vector3.new(0,math.clamp(workspace.Gravity,0,1000)/1000,0)
				Mover.MaxForce=Vector3.new(Limit,Limit,Limit)
			end
			Root.AssemblyLinearVelocity=Velocity
			if ClearAngular then Root.AssemblyAngularVelocity=Vector3.zero end
		end
		-- The dead torso can disappear while the detached Head remains valid.
		-- A missing torso must not abort the remaining part/mover updates.
		if not CollideFlingInfo then
			local Torso = Character:FindFirstChild("Torso") or Character:FindFirstChild("UpperTorso")
			if Torso and Torso.Parent and Torso:IsA("BasePart") and VendorMayWrite(Torso) then
				ApplySupport(Torso)
			end
		end
		for _, Mover in pairs(BodyVels) do
			local Part = Mover.Parent
			if Part and Part:IsA("BasePart") and VendorMayWrite(Part) then
				Mover.Velocity = Velocity
			end
		end
		local FlingPart = CollideFlingInfo and CollideFlingInfo[1]
		for _, Part in pairs(CharacterDescendants) do
			if Part:IsA("BasePart") and Part.Parent
				and (not FlingPart or Part.Name ~= FlingPart.Name)
				and VendorMayWrite(Part)
			then
				ApplySupport(Part,true)
			end
		end
		if UhhhhhhPhase=="PreSimulation" then for Root,Mover in pairs(UhhhhhhTBZOwnershipClaims) do
			if IsPermaDeath or not Root.Parent or not Mover.Parent then
				if Mover.Parent then Mover:Destroy() end
				UhhhhhhTBZOwnershipClaims[Root]=nil
			elseif not WrittenRoots[Root] then Mover.MaxForce=Vector3.zero end
		end end
		Global.UhhhhhhTBZGelatekPDVelocitySkips =
			(tonumber(Global.UhhhhhhTBZGelatekPDVelocitySkips) or 0) + Skipped
	end    if UhhhhhhPhase == "PreSimulation" then
        UhhhhhhTBZApplyBodySupport()
        return
    end
	if AlignReanimate == true and IsTorsoFling == true then
		CFrameAlign(CollideFlingInfo[1], CollideFlingInfo[2], CollideFlingInfo[3]) 
	end
	if IsTorsoFling == true then
		if RigType == "R6" then
			if FakeHum.MoveDirection.Magnitude < 0.1 then
				CollideFlingPart.AssemblyLinearVelocity = Velocity
			elseif FakeHum.MoveDirection.Magnitude > 0.1 then
				CollideFlingPart.AssemblyLinearVelocity = Vector3.new(1000,1000,1000)
			end
		else
			CollideFlingPart.AssemblyLinearVelocity = Velocity
			if FakeHum.MoveDirection.Magnitude < 0.1 then
				CollideFlingPart.RotVelocity = Vector3.new()
			elseif FakeHum.MoveDirection.Magnitude > 0.1 then
				CollideFlingPart.RotVelocity = Vector3.new(2500,2500,2500)
			end
		end
	else

	end
	if AlignReanimate == false then
		for _, v in pairs(CharacterDescendants) do -- [[ Main Things ]] --
			if v:IsA("Accessory") and v.Parent then
				local Target = UhhhhhhTBZAccessoryTargets[v]
				local Handle0 = v:FindFirstChild("Handle")
				local Handle1 = Target and Target:FindFirstChild("Handle")
				if BreakAccessoryWelds == true and Handle0 and Handle1 and Global.UhhhhhhTBZGelatekAccessoryWriterActive ~= true then
					CFrameAlign(Handle0, Handle1)
				end
			end
		end
		for i, v in pairs(Offsets) do
			if RigType == "R15" and R15ToR6 == true and Character:FindFirstChild(i) then
				CFrameAlign(Character:FindFirstChild(i), v[1], v[2])
			elseif RigType == "R15" and R15ToR6 == false and Character:FindFirstChild(i) then
				CFrameAlign(Character:FindFirstChild(i), FakeRig:FindFirstChild(i))
			elseif RigType == "R6" and Character:FindFirstChild(i) then
				CFrameAlign(Character:FindFirstChild(i), v[1])
			end
		end
		if BulletHatInfo then
			CFrameAlign(BulletHatInfo[1].Handle, BulletHatInfo[2], BulletHatInfo[3])
		end
		if BulletPartInfo and Global.PartDisconnected == false then
			if BulletPartInfo[6] and BulletPartInfo[6] == "yes" then
				FollowPhysicalRoot(CFrame.new(0,Root_Offset,0))
			else
				CFrameAlign(BulletPartInfo[1], BulletPartInfo[2], BulletPartInfo[3])
			end
		end
	end
	if not (Config.CurrentAngleBodyChain == true)
		and (RigType == "R15" or (RigType == "R6" and IsPermaDeath == false) or (RigType == "R6" and IsPermaDeath == true and IsBulletEnabled == false))
	then
		FollowPhysicalRoot(CFrame.new(0,Root_Offset,0))
	end
    UhhhhhhTBZApplyBodySupport()
end
local function UhhhhhhTBZSafeBodyStep(dt,Phase)
    if not UhhhhhhTBZRunActive() then return end
    local Started=Config.ProfileBegin and Config.ProfileBegin(Phase)
    local Ok,Reason=pcall(UhhhhhhTBZBodyStep,dt,Phase)
    if Config.ProfileFinish then Config.ProfileFinish(Phase,Started) end
    if not Ok then
        Global.UhhhhhhTBZGelatekBodyStepError=tostring(Reason)
        -- Keep diagnostics local; do not reset assemblies after a failed tick.
    else Global.UhhhhhhTBZGelatekBodyStepError=nil end
end
	table.insert(Events, RunService.PreSimulation:Connect(function(dt) UhhhhhhTBZSafeBodyStep(dt, "PreSimulation") end))
	table.insert(Events, RunService.PostSimulation:Connect(function(dt) UhhhhhhTBZSafeBodyStep(dt, "PostSimulation") end))

if DynamicalVelocity == true then
	local Y_Vel = Vector3.new(0, 25.45, 0) -- stability hlfdsajkladfjkladfs
	table.insert(Events, RunService.PreSimulation:Connect(function()
		local UhhhhhhControllerRoot = FakeRig and FakeRig:FindFirstChild("HumanoidRootPart")
		local UhhhhhhControllerHead = FakeRig and FakeRig:FindFirstChild("Head")
		if not UhhhhhhTBZRunActive() or not UhhhhhhControllerRoot or not UhhhhhhControllerHead then return end
		if OldVelocityMethod == true then
			Velocity = Vector3.new(UhhhhhhControllerRoot.CFrame.LookVector.X * 85, UhhhhhhControllerHead.Velocity.Y * 4, UhhhhhhControllerRoot.CFrame.LookVector.Z * 85)
		else
			if UhhhhhhControllerRoot.Velocity.Y > 0 and UhhhhhhControllerRoot.Velocity.Y < 3 then
				Y_Vel = Vector3.new(0,25.45,0)
			else
				Y_Vel = Vector3.new(0,28 + (FakeHum.JumpPower/12.5) + UhhhhhhControllerRoot.Velocity.Y/15, 0)
			end
			if FakeHum.MoveDirection.Magnitude < 0.1 then
				Velocity = Y_Vel
			elseif FakeHum.MoveDirection.Magnitude > 0.1 then
				Velocity = FakeHum.MoveDirection * 125 + Y_Vel
			end
		end
	end))
end
if AlignReanimate == true then
	for _, v in pairs(CharacterDescendants) do
		if v:IsA("Accessory") and v.Parent then
			local Target = UhhhhhhTBZAccessoryTargets[v]
			local Handle0 = v:FindFirstChild("Handle")
			local Handle1 = Target and Target:FindFirstChild("Handle")
			if BreakAccessoryWelds == true and Handle0 and Handle1 then
				Align(Handle0, Handle1)
			end
		end
	end
	for i, v in pairs(Offsets) do
		if RigType == "R15" and R15ToR6 == true and Character:FindFirstChild(i) then
			Align(Character:FindFirstChild(i), v[1], v[3])
		elseif RigType == "R15" and R15ToR6 == false and Character:FindFirstChild(i) and i ~= "HumanoidRootPart" then
			Align(Character:FindFirstChild(i), FakeRig:FindFirstChild(i))
			FollowPhysicalRoot()
		elseif RigType == "R6" and Character:FindFirstChild(i) then
			Align(Character:FindFirstChild(i), v[1])
		end
	end
	if BulletHatInfo then
		Align(BulletHatInfo[1].Handle, BulletHatInfo[2], BulletHatInfo[4], BulletPartInfo[5])
		BulletHatInfo[1].Handle.AlignOrientation.RigidityEnabled = true
	end
	if BulletPartInfo then
		Align(BulletPartInfo[1], BulletPartInfo[2], BulletPartInfo[4], BulletPartInfo[5])
	end
end
-- [[ Break Joints ]] --
if Config.OwnershipStage then Config.OwnershipStage("before-teardown",Character) end
if RigType=="R15" and not IsPermaDeath then
    Config.PrimeOwnership=true
    -- Start retention while the original, owned character is still joined;
    -- then seed the new independent assemblies immediately after teardown.
    UhhhhhhTBZSafeBodyStep(1/60,"PreSimulation")
end
for Index, Joint in ipairs(CharacterDescendants) do
	local BodyJoint = Joint:IsA("JointInstance") or Joint:IsA("WeldConstraint") or Joint:IsA("Constraint")
	local P0, P1
	if BodyJoint then P0, P1 = UhhhhhhTBZJointParts(Joint) end
	if BodyJoint and P0 and P1 and P0.Parent==Character and P1.Parent==Character then
		local KeepGroup=RigType=="R15" and type(Config.KeepR15GroupJoint)=="function" and Config.KeepR15GroupJoint(Joint,P0,P1)
		local Neck = (P0.Name=="Head" and (P1.Name=="Torso" or P1.Name=="UpperTorso"))
			or (P1.Name=="Head" and (P0.Name=="Torso" or P0.Name=="UpperTorso"))
		if KeepGroup then
			-- Keep the original enabled Neck and its local motor state.
		elseif not (IsPermaDeath==false and Neck and Joint:IsA("Motor6D") and Joint.Enabled~=false) then
			Joint:Destroy()
		end
	elseif Joint:IsA("Motor6D") or Joint.ClassName=="AnimationConstraint" then
		if BreakAccessoryWelds==true then Joint:Destroy() end

	elseif Joint.Name == "AccessoryWeld" then
		-- CharacterDescendants is the REAL character snapshot. Proxy/controller
		-- accessory welds live under FakeRig and must stay intact as targets.
		if BreakAccessoryWelds == true then
			Joint:Destroy()
		elseif false then -- retired selective policy; keeping welds means keeping every accessory
			local Attachment = Joint.Parent and Joint.Parent:FindFirstChildOfClass("Attachment")
			if DontBreakHairWelds == true and Attachment then
				if Attachment.Name ~= "HatAttachment" and Attachment.Name ~= "FaceFrontAttachment" and Attachment.Name ~= "HairAttachment" and Attachment.Name ~= "FaceCenterAttachment" then
					Joint:Destroy()
				end
			else
				Joint:Destroy()
			end
		end	
	end
end
if RigType=="R15" and type(Config.PrepareR15Groups)=="function" then Config.PrepareR15Groups(Character) end
if RigType=="R15" and not IsPermaDeath then
    -- Retain the original Character assignment until the separated assemblies
    -- have reported ownership on three consecutive physics samples.
    UhhhhhhTBZSafeBodyStep(1/60,"PreSimulation")
    local Deadline=os.clock()+4
    local Stable=0
    local Missing={}
    local Head,UpperTorso
    for _,Entry in ipairs(UhhhhhhTBZOwnershipParts) do
        if Entry.Name=="Head" then Head=Entry.Part end
        if Entry.Name=="UpperTorso" then UpperTorso=Entry.Part end
    end
    repeat
        table.clear(Missing)
        local Seen={}
        for _,Entry in ipairs(UhhhhhhTBZOwnershipParts) do
            local Part=Entry.Part
            if not Part or Part.Parent~=Character then
                table.insert(Missing,Entry.Name.." (missing)")
            else
                local Root=Part.AssemblyRootPart or Part
                local NeckPair=(Part==Head or Part==UpperTorso) and (Root==Head or Root==UpperTorso)
                if Root~=Part and not NeckPair then
                    -- A still-connected avatar must not pass because only its
                    -- original HumanoidRootPart reports ownership.
                    table.insert(Missing,Entry.Name.." (still joined)")
                elseif Root.Anchored or not Root:IsDescendantOf(Character) then
                    table.insert(Missing,Entry.Name.." (invalid assembly)")
                else
                    if Seen[Root]==nil then
                        local Ok,Owned=pcall(isnetworkowner,Root)
                        Seen[Root]=Ok and Owned==true
                    end
                    if not Seen[Root] then table.insert(Missing,Entry.Name) end
                end
            end
        end
        if not UhhhhhhTBZRunActive() or not Character.Parent or Player.Character~=Character then
            table.insert(Missing,"physical character changed")
            Stable=0
            break
        end
        Stable=#Missing==0 and Stable+1 or 0
        if Stable>=3 then break end
        RunService.PostSimulation:Wait()
    until os.clock()>=Deadline
    Config.PrimeOwnership=nil
    Global.UhhhhhhTBZGelatekOwnershipHandoff={Ready=Stable>=3,StableSamples=Stable,Unowned=table.clone(Missing)}
    if Stable<3 then
        UhhhhhhTBZPauseOwnershipClaims()
        error("R15 non-PD ownership handoff failed before controller assignment: "..table.concat(Missing,", "))
    end
end
if Config.OwnershipStage then Config.OwnershipStage("after-teardown",Character) end
local CurCameraOffset = workspace.CurrentCamera.CFrame
workspace.CurrentCamera.CFrame = CurCameraOffset
Player.Character = FakeRig
workspace.CurrentCamera.CFrame = CurCameraOffset
workspace.CurrentCamera.CameraSubject = FakeHum
workspace.CurrentCamera.CFrame = CurCameraOffset
Global.UhhhhhhTBZGelatekControllerReady = true

-- "Disable Gelatek's Own Animator" means do not start Gelatek's legacy
-- DesiredAngle animator. It must not remove the Roblox Animator used by generic
-- animation-based movesets.
if not FakeHum:FindFirstChildOfClass("Animator") then
	Instance.new("Animator", FakeHum)
end

if AreAnimationsDisabled == false then
	if (RigType == "R15" and R15ToR6 == true) or RigType == "R6" then
		R6Animate()
	elseif RigType == "R15" and R15ToR6 == false then
		local SourceAnimate = Character:FindFirstChild("Animate")
		local TargetAnimate = FakeRig:FindFirstChild("Animate")
		if SourceAnimate and SourceAnimate:IsA("LocalScript") then
			local Anim = SourceAnimate:Clone()
			if TargetAnimate then
				TargetAnimate:Destroy()
			end
			Anim.Parent = FakeRig
			Anim.Disabled = false
		elseif TargetAnimate and TargetAnimate:IsA("LocalScript") then
			TargetAnimate.Disabled = false
		else
			warn("Gelatek controller has no usable Animate LocalScript")
		end
	end
end
if IsLoadLibraryEnabled == true and (not RunService:IsStudio()) then
	task.spawn(function()
		if not UhhhhhhTBZRunActive() then return end
		local Ok, Reason = pcall(function()
			local Source = game:HttpGet("https://raw.githubusercontent.com/Gelatekussy/GelatekReanimate/e776bcda907bcabade98d0ef671fce0c72e237e7/Addons/LoadLibrary.lua")
			if not UhhhhhhTBZRunActive() then return end
			local Chunk, CompileReason = loadstring(Source, "@Gelatek/LoadLibrary")
			assert(Chunk, tostring(CompileReason or "library compiler returned no chunk"))
			Chunk()
		end)
		if not Ok and UhhhhhhTBZRunActive() then warn("Gelatek optional library: " .. tostring(Reason)) end
	end)
end
table.insert(Events,FakeHum.Died:Connect(function()
	if Global.UhhhhhhTBZGelatekBridgeStopping == true then
		return
	end
	local ControllerDied = Global.UhhhhhhTBZGelatekControllerDied
	if type(ControllerDied) == "function" then
		pcall(ControllerDied, FakeRig)
	end
	Death()
end))
-- The bridge owns Character reassignment and calls Death explicitly.

task.spawn(function()
	if IsBulletEnabled == true and BulletAfterReanim == true then
		task.wait(2.5)
		if not UhhhhhhTBZRunActive() then return end
		Global.PartDisconnected = true
		local Held = false
		local Players = game:GetService("Players")
		local Bullet = Character:FindFirstChild("Bullet")
		local Highlight = FakeRig:FindFirstChild("FlingerHighlighter")
		if not Bullet or not Bullet:IsA("BasePart") then
			warn("Gelatek bullet addon skipped: mapped Bullet part is missing")
			return
		end
		local function DestroyBulletObject(Name)
			local Object = Bullet:FindFirstChild(Name)
			if Object then
				Object:Destroy()
			end
		end
		DestroyBulletObject("AntiRotation")
		if AlignReanimate == true then
			DestroyBulletObject("GelatekAP2")
			DestroyBulletObject("AlignPosition_1")
			DestroyBulletObject("AlignOrientation")
		end
		Bullet.Transparency = 1
		local Mouse = Players.LocalPlayer:GetMouse()
		local Power = UhhhhhhTBZTrack(Instance.new("BodyAngularVelocity"))
		local Position = UhhhhhhTBZTrack(Instance.new("BodyPosition"))
		Position.Position = Bullet.Position
		Position.MaxForce = Vector3.new(math.huge,math.huge,math.huge)
		Position.P = 25000
		Position.D = 200
		Power.MaxTorque = Vector3.new(math.huge,math.huge,math.huge)
		Power.P = math.huge
		Power.AngularVelocity = Vector3.new(20000,20000,20000)
		table.insert(Global.TableOfEvents, Mouse.Button1Down:Connect(function()
			Held = true
		end))
		table.insert(Global.TableOfEvents, Mouse.Button1Up:Connect(function()
			Held = false
		end))
		
		Power.Parent = Bullet
		Position.Parent = Bullet
		coroutine.wrap(function()
			while UhhhhhhTBZRunActive() and Position.Parent do
				Position.P = 25000
				task.wait(5)
				Position.P = 50000
				task.wait(1)
			end
		end)()
		table.insert(Global.TableOfEvents, game:GetService("RunService").Heartbeat:Connect(function()
			local Hue = tick() % 5/5
			pcall(function()
				if Held then
					if LockBulletOnTorso == true then
						if Mouse.Target:IsA("BasePart") then
							if Players:GetPlayerFromCharacter(Mouse.Target.Parent) then
								if Mouse.Target.Parent.Name ~= Players.LocalPlayer.Name then
									local Target = Mouse.Target.Parent:FindFirstChild("Torso") or Mouse.Target.Parent:FindFirstChild("Head") or Mouse.Target.Parent:FindFirstChildWhichIsA("BasePart")
									Position.Position = Target.Position
								end
							elseif Players:GetPlayerFromCharacter(Mouse.Target.Parent.Parent) then
								if Mouse.Target.Parent.Parent.Name ~= Players.LocalPlayer.Name then
									local Target = Mouse.Target.Parent.Parent:FindFirstChild("Torso") or Mouse.Target.Parent.Parent:FindFirstChild("Head") or Mouse.Target.Parent.Parent:FindFirstChildWhichIsA("BasePart")
									Position.Position = Target.Position
								end
							else
								Position.Position = Mouse.Hit.Position
							end
						end
					else
						if Mouse.Target:IsA("BasePart") then
							Position.Position = Mouse.Hit.Position
						end
					end
				else
					Position.Position = FakeRig["HumanoidRootPart"].Position
				end
				Highlight.Color3 = Color3.fromHSV(Hue, 1, 1)
			end)
		end))
	end
end)
if DetailedCredits == true then
	task.spawn(function()
		local ScreenGui = Instance.new("ScreenGui")
		local DefaultSample = Instance.new("Frame")
		local TextLabel = Instance.new("TextLabel")
		local UITextSizeConstraint = Instance.new("UITextSizeConstraint")
		local TextLabel_2 = Instance.new("TextLabel")
		local UITextSizeConstraint_2 = Instance.new("UITextSizeConstraint")
		local Cat = Instance.new("Frame")
		local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local UIStroke = Instance.new("UIStroke")
		local Sound = Instance.new("Sound")
		--Properties:
		if not RunService:IsStudio() then
			ScreenGui.Parent = game.CoreGui
		else
			ScreenGui.Parent = Player.PlayerGui
		end
		DefaultSample.Name = "DefaultSample"
		DefaultSample.Parent = ScreenGui
		DefaultSample.AnchorPoint = Vector2.new(0.5, 0.5)
		DefaultSample.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		DefaultSample.BackgroundTransparency = 0.700
		DefaultSample.BorderSizePixel = 0
		DefaultSample.Position = UDim2.new(0.5, 0, -1.5, 0)
		DefaultSample.Size = UDim2.new(0.363999993, 0, 1.5, 0)

		UIStroke.Parent = DefaultSample
		UIStroke.ApplyStrokeMode = 1
		UIStroke.Thickness = 4
		UIStroke.Color = Color3.fromRGB(172, 172, 172)
		
		TextLabel.Parent = DefaultSample
		TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TextLabel.BackgroundTransparency = 1.000
		TextLabel.AnchorPoint = Vector2.new(0.5,0.5)
		TextLabel.Position = UDim2.new(0.5, 0, 0.190133557, 0)
		TextLabel.Size = UDim2.new(1, 0, 0.0285421945, 0)
		TextLabel.Font = Enum.Font.Arcade
		TextLabel.Text = "CREDITS (V1.5.5)"
		TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		TextLabel.TextScaled = true
		TextLabel.TextSize = 14.000
		TextLabel.TextStrokeTransparency = 0.000
		TextLabel.TextWrapped = true

		UITextSizeConstraint.Parent = TextLabel
		UITextSizeConstraint.MaxTextSize = 30

		Sound.Parent = DefaultSample
		Sound.SoundId = "rbxassetid://3216912628"
		Sound.Volume = 0.25
		
		TextLabel_2.Parent = DefaultSample
		TextLabel_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TextLabel_2.BackgroundTransparency = 1.000
		TextLabel_2.Position = UDim2.new(0.0301664975, 0, 0.225778505, 0)
		TextLabel_2.Size = UDim2.new(0.943056703, 0, 0.3, 0)
		TextLabel_2.Font = Enum.Font.Arcade
		TextLabel_2.Text = [[GELATEK
		Reanimate Itself, New Low Jitter and more, 



		PRODUCTIONTAKEONE
		Optimization, Helpful with tweaks and some stuff.



		MYWORLD
		Delayless Method, Inspiration



		MIZT
		Hat Renamer, Inspiration
		
		
		4EYEDFOOL
		Artifical Heartbeat


		FNF SONIC.EXE TEAM
		Inspiration for the Credit GUI
		]]
		TextLabel_2.TextColor3 = Color3.fromRGB(255, 255, 255)
		TextLabel_2.TextScaled = true
		TextLabel_2.TextSize = 14.000
		TextLabel_2.TextStrokeTransparency = 0.000
		TextLabel_2.TextWrapped = true
		TextLabel_2.TextYAlignment = Enum.TextYAlignment.Top

		UITextSizeConstraint_2.Parent = TextLabel_2
		UITextSizeConstraint_2.MaxTextSize = 35

		Cat.Name = "Cat"
		Cat.Parent = DefaultSample
		Cat.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Cat.BackgroundTransparency = 1.000
		Cat.AnchorPoint = Vector2.new(0.5,0.5)
		Cat.Position = UDim2.new(0.5,0,0.7, 0)
		Cat.Size = UDim2.new(0.289978415, 0, 0.139616504, 0)

		UIAspectRatioConstraint.Parent = Cat

		if not RunService:IsStudio() then
			local getsynasset = getsynasset or getcustomasset or function() end 
			local request = syn and syn.request or http and http.request or request or function() end
			local isfile = isfile or readfile and function(filename) local succ,a = pcall(function() local b = readfile(filename) end) return succ end or function() end
				
			local Video = Instance.new("VideoFrame"); do
				Video.Size = UDim2.new(1,0,1,0)
				Video.Position = UDim2.new(0,0,0,0)
				Video.Looped = true
				Video.Parent = Cat
			end
			if false then -- legacy cat.webm promo disabled; it breaks sandboxed mobile filesystems
				if not isfile("cat.webm") then
					local Response, TempFile = request({Url = "https://cdn.discordapp.com/attachments/971520525736218766/1008731543298117692/cat.webm",Method = 'GET'})
					if Response.StatusCode == 200 then
						writefile("cat.webm",Response.Body)
					end
				end
				Video.Video = getsynasset("cat.webm")
				Video:Play()
				Sound:Play()
				DefaultSample:TweenPosition(UDim2.new(0.5,0,0.5,0), Enum.EasingDirection.InOut, Enum.EasingStyle.Quart, 1, false)
				task.wait(3.5)
				DefaultSample:TweenPosition(UDim2.new(0.5,0,2.5,0), Enum.EasingDirection.InOut, Enum.EasingStyle.Quart, 1, false)
				task.wait(2.5)
				ScreenGui:Destroy()
			else
				Video.Visible = false
			end
		end
	end)
else

end
-- legacy promo hooks removed
end, debug.traceback)
if not StartupOk and UhhhhhhTBZRunActive() then
	Global.UhhhhhhTBZGelatekStartupError = tostring(StartupError)
	local Stop = Global.UhhhhhhTBZGelatekStop
	if not Global.UhhhhhhTBZGelatekControllerReady and type(Stop) == "function" then pcall(Stop) end
end
end)

end

RunGelatek()

local rig
local deadline = os.clock() + 30
repeat
	task.wait(0.2)
	local c = player.Character
	if c and c.Name == "GelatekReanimate" and Env.UhhhhhhTBZGelatekControllerReady then rig = c end
until rig or Env.UhhhhhhTBZGelatekStartupError or os.clock() > deadline
if not rig then
	Env.OkayGelatek = nil
	warn("[OKAY] Gelatek khong khoi dong duoc: " .. tostring(Env.UhhhhhhTBZGelatekStartupError or "qua thoi gian"))
	return
end
local hum = rig:FindFirstChildOfClass("Humanoid")
pcall(function() hum.RequiresNeck = false end)
hum.BreakJointsOnDeath = false

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn = "OkayGelatekGui", false
gui.Parent = player:WaitForChild("PlayerGui")
local button = Instance.new("TextButton")
button.Size, button.Position = UDim2.fromOffset(110, 36), UDim2.new(0, 12, 0.5, -18)
button.BackgroundColor3, button.TextColor3 = Color3.fromRGB(140, 48, 70), Color3.new(1, 1, 1)
button.Font, button.TextSize, button.Text, button.Parent = Enum.Font.GothamBold, 13, "STOP  [K]", gui
Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
local input
local function stop()
	if not Env.OkayGelatek then return end
	Env.OkayGelatek = nil
	input:Disconnect()
	gui:Destroy()
	local off = Env.UhhhhhhTBZGelatekStop
	if off then pcall(off) end
end
button.Activated:Connect(stop)
input = game:GetService("UserInputService").InputBegan:Connect(function(i, typing)
	if not typing and i.KeyCode == Enum.KeyCode.K then stop() end
end)
rig.AncestryChanged:Connect(function(_, parent)
	if not parent then stop() end
end)

task.wait(0.5)
loadstring(game:HttpGet("https://raw.githubusercontent.com/nnn909019-lang/okay-hub/main/okay_script_v32.lua"))()
