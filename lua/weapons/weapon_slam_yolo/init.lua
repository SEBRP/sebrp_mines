util.AddNetworkString("slam_yolo")

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

include("shared.lua")

function SWEP:Think()
	self:ChangeAnimation()

	self:NextThink(CurTime() + 0.25)
	return true
end

function SWEP:Reload()
	if not self.Cooldown then self.Cooldown = 0 end
	if self.Cooldown > SysTime() then return end
	self.Cooldown = SysTime() + 2

	if self.CurrentGroup == "Tripmines" then
		local changed = {}
		for _, slam in pairs(self.Satchels[self.CurrentGroup]) do
			if (slam and IsValid(slam)) then
				table.insert(changed, {slam:EntIndex(), not slam:IsActive()})
				slam:SetDefusable(not slam:IsActive())
			end
		end

		if #changed > 0 then
			hook.Run("SEBRP.TripmineToggled", self:GetOwner(), changed)
		end
	end
end

net.Receive("slam_yolo", function(_len, ply)
	local group_name = net.ReadString()
	local weapon = ply:GetActiveWeapon()

	if (IsValid(weapon) and string.StartsWith(weapon:GetClass(), "weapon_slam_yolo")) then
		weapon.CurrentGroup = group_name
	end
end)