AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:Use(ply)
	//local placer = self:GetPlacer()
	local defusable = self:GetDefusable()

	if (IsValid(ply) and defusable) then
		MineSweeper:StartGame(ply, self.field)

		hook.Add("Minesweeper:Win", self, function(_ent, _ply, _gameid, field)
			if (self.field.uuid == field.uuid) then
				self:SetBodygroup(0, 0)
				self:SetDefusable(false)
			end
		end)

		hook.Add("Minesweeper:Lost", self, function(_ent, _ply, _gameid, f)
			if (self.field.uuid == f.uuid) then
				self:StartExplode(true)
			end
		end)
	elseif (not defusable) then
		sound.Play(self.BeepSound, self:GetPos(), 65, 110, 0.7)
		self.field = nil
		timer.Simple(0.5, function()
			if (IsValid(self)) then
				self:Arm()
			end
		end)
	end
end

function ENT:Arm()
	if not self.field then
		self.field = MineSweeper:CreateField(10, 10, .15)
	end
end

function ENT:OnRemove()
end
