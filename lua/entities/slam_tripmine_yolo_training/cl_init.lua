include("shared.lua")

ENT.LaserMaterial = Material("trails/laser")
ENT.BeamSize = 5
ENT.BeamColor = Color(255, 0, 0, 255)

function ENT:ActivateSLAM()
	if (IsValid(self)) then
		timer.Create("LaserRefresh" .. self:EntIndex(), 5, 0, function()
			if not IsValid(self) then timer.Remove("LaserRefresh" .. self:EntIndex()) return end

			self.LaserPos = self:GetAttachment(self:LookupAttachment("beam_attach")).Pos
			local ignore = ents.GetAll()
			local tr = util.QuickTrace(self.LaserPos, self:GetUp() * 10000, ignore)
			self.LaserEndPos = tr.HitPos
		end)

		self.LaserPos = self:GetAttachment(self:LookupAttachment("beam_attach")).Pos
		local ignore = ents.GetAll()
		local tr = util.QuickTrace(self.LaserPos, self:GetUp() * 10000, ignore)
		self.LaserEndPos = tr.HitPos

		// Draw a red dot above the mine
		local mat = Material("sprites/light_glow02_add")
		local status = {
			[0] = Color(0, 255, 0, 255),	// Defused / Disarmed
			[1] = Color(251, 255, 0),		// Armed
			[2] = Color(255, 0, 0, 255)	// Exploded
		}

		hook.Add("PostDrawTranslucentRenderables", self, function()
			if (IsValid(self) and self:IsActive()) then
				render.SetMaterial(self.LaserMaterial)
				render.DrawBeam(self.LaserPos, self.LaserEndPos, self.BeamSize, 1, 1, self.BeamColor)
			end

			// Draw a red dot above the mine
			local pos = self:GetPos() + self:GetForward() * -7
			local ang = self:GetAngles()
			ang:RotateAroundAxis(ang:Forward(), 90)
			ang:RotateAroundAxis(ang:Right(), 90)
			render.SetMaterial(mat)
			render.DrawSprite(pos, 20, 20, status[self:GetStatus()])
		end)
	end
end
