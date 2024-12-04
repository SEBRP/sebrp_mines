AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")


function ENT:Disarm(ply)
	local owner = self:GetPlacer()

	if (IsValid(owner)) then
		print("Disarmed mine of " .. owner:Nick() .. " by " .. ply:Nick())
	end

	self:SetBodygroup(0, 0)
	self:SetDefusable(false)
end

function ENT:OnRemove()
end
