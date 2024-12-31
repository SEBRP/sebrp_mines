AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:Use(ply)
	local placer = self:GetPlacer()
	local defusable = self:GetDefusable()

	if (IsValid(ply) and defusable) then
		MineSweeper:StartGame(ply, self.field)
		hook.Run("SEBRP.DefusionStart", ply, self)

		hook.Add("Minesweeper:Win", self, function(_ent, def_ply, _gameid, field)
			if (self.field.uuid == field.uuid) then
				self:SetBodygroup(0, 0)
				self:SetDefusable(false)
				self:SetStatus(0)
				hook.Run("SEBRP.MineDefused", def_ply, placer, self)
			end
		end)

		hook.Add("Minesweeper:Lost", self, function(_ent, def_ply, _gameid, f)
			if (self.field.uuid == f.uuid) then
				self:SetDefusable(false)
				self:SetStatus(2)
				hook.Run("SEBRP.MineDefusionFail", def_ply, placer, self)
			end
		end)
	elseif (not defusable) then
		sound.Play(self.BeepSound, self:GetPos(), 65, 110, 0.7)
		self.field = nil
		timer.Simple(3, function()
			if (IsValid(self)) then
				self:ActivateSLAM()
			end
		end)
	end
end

function ENT:ActivateSLAM()
	if (IsValid(self)) then
		self.LaserPos = self:GetAttachment(self:LookupAttachment("beam_attach")).Pos

		timer.Create("LaserRefresh" .. self:EntIndex(), 5, 0, function()
			if not IsValid(self) then timer.Remove("LaserRefresh" .. self:EntIndex()) return end

			self.LaserPos = self:GetAttachment(self:LookupAttachment("beam_attach")).Pos
			local ignore = ents.GetAll()
			local tr = util.QuickTrace(self.LaserPos, self:GetUp() * 10000, ignore)
			self.LaserEndPos = tr.HitPos
		end)

		local ignore = ents.GetAll()
		local tr = util.QuickTrace(self.LaserPos, self:GetUp() * 10000, ignore)
		self.LaserLength = tr.Fraction
		self.LaserEndPos = tr.HitPos

		self:SetDefusable(true)
		self:SetBodygroup(0, 1)

		sound.Play(self.BeepSound, self:GetPos(), 65, 110, 0.7)

		self:SetStatus(1)
		if not self.field then
			self.field = MineSweeper:CreateField(10, 10, .15)
			hook.Run("SEBRP.GeneratedGame", self, self.field)
		end
	end
end

function ENT:Think()
	if (IsValid(self) and self:IsActive()) then
		local tr = util.QuickTrace(self.LaserPos, self:GetUp() * 10000, self)

		if (tr.Fraction < self.LaserLength and (not self.Exploding)) then
			local ent = tr.Entity

			if IsValid(ent) and self:GetStatus() == 1 then
				self:SetStatus(2)
				self:SetDefusable(false)

				hook.Run("SEBRP.MineTriggered", ent, self:GetPlacer(), self)
			end
		end

		self:NextThink(CurTime() + 0.05)
		return true
	end
end