AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:DecreaseSatchel()
	local weapon = self:GetPlacedBy()
	if (IsValid(weapon)) then
		weapon:ChangeActiveSatchel(-1)
	end
end

function ENT:Disarm(ply)
	local placer = self:GetPlacer()

	if (IsValid(placer)) then
		print("Disarmed mine of " .. placer:Nick() .. " by " .. ply:Nick())
	end

	self:DecreaseSatchel()

	self:SetBodygroup(0, 0)
	self:SetDefusable(false)
end

function ENT:OnRemove()
	if (self:IsActive()) then
		self:DecreaseSatchel()
	end
end
