DEFINE_BASECLASS("slam_base_yolo")

function ENT:Initialize()
	if (IsValid(self)) then

		self.IsTripmine = true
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

		timer.Simple(1, function() if IsValid(self) then self:ActivateSLAM() self:SetDefusable(false) end end)
	end
end
