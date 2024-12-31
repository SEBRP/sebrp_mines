include("shared.lua")

ENT.LaserMaterial = Material("trails/laser")
ENT.BeamSize = 5
ENT.BeamColor = Color(255, 0, 0, 255)

function ENT:ActivateSLAM()
	if (IsValid(self)) then
		self.LaserPos = self:GetAttachment(self:LookupAttachment("beam_attach")).Pos

		local ignore = ents.GetAll()
		local tr = util.QuickTrace(self.LaserPos, self:GetUp() * 10000, ignore)
		self.LaserEndPos = tr.HitPos

		self:SetDefusable(true)

		hook.Add("PostDrawTranslucentRenderables", self, function()
			if (IsValid(self) and self:IsActive()) then
				render.SetMaterial(self.LaserMaterial)
				render.DrawBeam(self.LaserPos, self.LaserEndPos, self.BeamSize, 1, 1, self.BeamColor)
			end
		end)
	end
end
