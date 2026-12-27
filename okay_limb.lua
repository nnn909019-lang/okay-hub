-- OKAY LIMB: LimbReanimate (HiddenProto, ban ghim v1.14.0; ky thuat cua STEVETHEREALONE) + okay script
-- Che do Origin Only: rig la ban sao nhan vat, animation/emote cua okay script chay thang len rig
if _G.OkayLimbStarted then warn("[OKAY] dang chay roi, vao lai game neu muon chay lai") return end
if game:GetService("Players").LocalPlayer.Character == nil then game:GetService("Players").LocalPlayer.CharacterAdded:Wait() end
_G.OkayLimbStarted = true

loadstring(game:HttpGet("https://raw.githubusercontent.com/HiddenProto/LimbReanimate/v1.14.0/src/LimbReanimate.lua"))()
local lr = _G.LimbReanimate
lr.Reanimate.RigSource = 1 -- Origin Only
task.spawn(lr.LimbReanimator.Start)

local deadline = os.clock() + 30
repeat task.wait(0.2) until (lr.Reanimate.Character and lr.LimbReanimator.Status
	and string.find(tostring(lr.LimbReanimator.Status), "RUNNING")) or os.clock() > deadline
if not lr.Reanimate.Character then
	_G.OkayLimbStarted = nil
	warn("[OKAY] reanimate khong khoi dong duoc: " .. tostring(lr.LimbReanimator.Status))
	return
end
task.wait(0.5)
loadstring(game:HttpGet("https://raw.githubusercontent.com/nnn909019-lang/okay-hub/main/okay_script_v31.lua"))()
