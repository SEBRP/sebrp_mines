AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:Use(ply)
	local placer = self:GetPlacer()

	if (IsValid(placer)) then
		print("Disarmed mine of " .. placer:Nick() .. " by " .. ply:Nick())
	else
		print("Disarmed mine by " .. ply:Nick())
	end


	self:SetBodygroup(0, 0)
	self:SetDefusable(false)
end

function ENT:OnRemove()
end
