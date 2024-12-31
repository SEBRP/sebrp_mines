DEFINE_BASECLASS("slam_base_yolo")
ENT.Spawnable = true
ENT.PrintName = "Trainings Mine"
ENT.Category = "SEBRP - Mines"

function ENT:Initialize()
	if (IsValid(self)) then

		self.IsTripmine = true
		self.IsTrainingsMine = true
		self:SetModel(self.Model)

		if SERVER then
			self:PhysicsInit(SOLID_VPHYSICS)
			self:SetMoveType(MOVETYPE_NONE)
		end
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

		if SERVER then
			self:SetUseType(SIMPLE_USE)
			self:SetMaxHealth(10)
		end
		self:SetHealth(10)

		if (not self:GetPlacer()) then
			self:SetPlacer(nil)
		end

		self:SetDefusable(false)
		self.Exploding = false
		self:SetBodygroup(0, 1)

		local phys = self:GetPhysicsObject()
		if (IsValid(phys)) then
			phys:Wake()
			phys:EnableMotion(false)
		end

		self:SetStatus(0) // Defused + Disarmed
		self:ActivateSLAM()
	end
end

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Defusable") // same as active on C4, just for defuser compatibility
	self:NetworkVar("Int", 0, "Status") // 0 = Disarmed / Defused, 1 = Armed, 2 = Exploded
end


function ENT:OnTakeDamage()
	self:SetStatus(2) // Exploded
	self:SetDefusable(false)
end

function ENT:StartExplode()
end

function ENT:Explode()
end