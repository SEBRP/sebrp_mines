--- Author informations ---
ENT.Author = "Zaratusa, YoloTM"
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.BeepSound = Sound("weapons/c4/c4_beep1.wav")
ENT.PreExplosionSound = Sound("weapons/c4/c4_beep1.wav")
ENT.ExplosionSound = Sound("Weapon_SLAM.SatchelDetonate")
ENT.Model = Model("models/weapons/w_slam.mdl")

ENT.BlastRadius = 200
ENT.BlastDamage = 1000
ENT.IsSEBRPMine = true

AccessorFunc(ENT, "Placer", "Placer") -- using Placer instead of Owner, so everyone can damage the SLAM

-- function for better legibility
function ENT:IsActive()
	return self:GetDefusable()
end

-- function for defuser
function ENT:Defusable()
	return self:GetDefusable()
end

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Defusable") -- same as active on C4, just for defuser compatibility
end

function ENT:OnTakeDamage(dmginfo)
	if (IsValid(self)) then
		-- it can still explode, even if defused
		self:SetHealth(self:Health() - dmginfo:GetDamage())
		if (self:Health() <= 0) then
			self:StartExplode(false)
		end
	end
end

function ENT:StartExplode(checkActive)
	if (!self.Exploding) then
		self:EmitSound(self.PreExplosionSound)
		timer.Simple(0.15, function() if (IsValid(self)) then self:Explode(checkActive) end end)
	end
end

function ENT:Explode(checkActive)
	if (IsValid(self) and !self.Exploding) then
		if (checkActive and !self:IsActive()) then return end
		self.Exploding = true
		self:EmitSound(self.ExplosionSound, 60, math.random(125, 150))

		local pos = self:GetPos()
		local radius = self.BlastRadius
		local damage = self.BlastDamage
		local dmg = DamageInfo()
		dmg:SetDamageType(DMG_BLAST)
		dmg:SetDamage(damage)
		dmg:SetInflictor(self)
		dmg:SetAttacker(self:GetPlacer())
		dmg:SetDamageForce(self:GetUp() * 1000)

		util.BlastDamageInfo( dmg, pos, radius)

		local effect = EffectData()
		effect:SetStart(pos)
		effect:SetOrigin(pos)
		effect:SetScale(radius)
		effect:SetRadius(radius)
		effect:SetMagnitude(damage)
		util.Effect("Explosion", effect, true, true)

		hook.Run("SEBRP.MineExploded", self:GetPlacer(), self:EntIndex())
		self:Remove()
	end
end

function ENT:Use(activator)
	if (IsValid(self) and (!self.Exploding) and IsValid(activator) and activator:IsPlayer() and IsValid(placer) and placer:IsPlayer() and activator == placer) then
		self:SetDefusable(!self:IsActive())

		if (self:IsActive()) then
			self:EmitSound(self.BeepSound)
		end

		self:EmitSound(self.BeepSound)
		self:SetBodygroup(0, self:IsActive() and 1 or 0)
	end
end
