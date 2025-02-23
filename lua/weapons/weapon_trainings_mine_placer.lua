SWEP.Author = "YoloTM"

SWEP.Base = "weapon_base"
SWEP.Category = "SEB:RP - Mines"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "Trainings Mine Placer" -- The name of the weapon

SWEP.Slot = 5

SWEP.Primary.Ammo = "none"
SWEP.Primary.Delay = 2
SWEP.Primary.Automatic = false
SWEP.Primary.DefaultClip = 5
SWEP.Primary.ClipSize = 10
SWEP.Secondary.Delay = 2
SWEP.FiresUnderwater = true

SWEP.HoldType = "slam"
SWEP.ViewModel = Model("models/weapons/v_slam.mdl")
SWEP.WorldModel	= Model("models/weapons/w_slam.mdl")

SWEP.PlacedMines = {}

function SWEP:SetupDataTables()
end

function SWEP:Initialize()
end

function SWEP:PrimaryAttack()
	if (self:GetNextPrimaryFire() >= CurTime() or CLIENT) then return end

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)

	local tr = self:GetOwner():GetEyeTrace()
	local ent = ents.Create("slam_tripmine_yolo_training")

	if not (IsValid(ent)) then return end

	ent:SetPos(tr.HitPos + tr.HitNormal * 2)
	ent:SetAngles(tr.HitNormal:Angle() + Angle(90, 0, 0))
	ent:Spawn()
	ent:ActivateSLAM()

	table.insert(self.PlacedMines, ent)
end

function SWEP:SecondaryAttack()
	if (self:GetNextSecondaryFire() >= CurTime() or CLIENT) then return end

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)

	local tr = self:GetOwner():GetEyeTrace()
	local ent = tr.Entity

	if (IsValid(ent) and ent:GetClass() == "slam_tripmine_yolo_training") then
		ent:Remove()
	end
end

function SWEP:Deploy()
	return true
end

function SWEP:Reload()
	if (self:GetNextPrimaryFire() >= CurTime() or CLIENT) then return end

	self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
	self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)

	for _, v in pairs(self.PlacedMines) do
		if not IsValid(v) then continue end
		v:ActivateSLAM()
	end
end

function SWEP:DrawHUD()
	draw.RoundedBox(0, ScrW() / 2 - 200, ScrH() - 150, 400, 127, Color(0, 0, 0, 200))
	draw.DrawText("Left Click: Place Mine", "Trebuchet24", ScrW() / 2, ScrH() - 125, color_white, TEXT_ALIGN_CENTER)
	draw.DrawText("Right Click: Remove Mine", "Trebuchet24", ScrW() / 2, ScrH() - 100, color_white, TEXT_ALIGN_CENTER)
	draw.DrawText("Reload: Arm placed Mines", "Trebuchet24", ScrW() / 2, ScrH() - 75, color_white, TEXT_ALIGN_CENTER)
end