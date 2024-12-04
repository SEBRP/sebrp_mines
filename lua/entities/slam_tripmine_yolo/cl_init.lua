include("shared.lua")

ENT.LaserMaterial = Material("trails/laser")
local BeamSettings = {
	{ size = 1.0, color = Color( 55, 0, 0, 255) },
	{ size = 2.0, color = Color(105, 0, 0, 255) },
	{ size = 3.0, color = Color(155, 0, 0, 255) },
	{ size = 4.0, color = Color(205, 0, 0, 255) },
	{ size = 5.0, color = Color(255, 0, 0, 255) }
}

local beamSize = 1
function ENT:ActivateSLAM()
	if (IsValid(self)) then
		self.LaserPos = self:GetAttachment(self:LookupAttachment("beam_attach")).Pos

		local ignore = ents.GetAll()
		local tr = util.QuickTrace(self.LaserPos, self:GetUp() * 10000, ignore)
		self.LaserLength = tr.Fraction
		self.LaserEndPos = tr.HitPos

		self:SetDefusable(true)

		hook.Add("PostDrawTranslucentRenderables", self, function()
			if (IsValid(self) and self:IsActive()) then
				render.SetMaterial(self.LaserMaterial)
				if (self:GetDefusable()) then
					render.DrawBeam(self.LaserPos, self.LaserEndPos, BeamSettings[5].size, 1, 1, BeamSettings[5].color)
				else
					render.DrawBeam(self.LaserPos, self.LaserEndPos, BeamSettings[beamSize].size, 1, 1, BeamSettings[beamSize].color)
				end
			end
		end)
	end
end
