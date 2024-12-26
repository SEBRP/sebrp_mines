util.AddNetworkString("slam_yolo")

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

include("shared.lua")

function SWEP:Think()
	self:ChangeAnimation()

	self:NextThink(CurTime() + 0.25)
	return true
end

-- Reload does nothing
function SWEP:Reload()
end

net.Receive("slam_yolo", function(_len, ply)
	local group_name = net.ReadString()
	local weapon = ply:GetActiveWeapon()

	if (IsValid(weapon) and string.StartsWith(weapon:GetClass(), "weapon_slam_yolo")) then
		weapon.CurrentGroup = group_name
	end
end)