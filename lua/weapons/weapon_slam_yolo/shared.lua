SWEP.Author = "Zaratusa, YoloTM"

SWEP.Base = "weapon_base"
SWEP.Category = "SEB:RP"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "Trip Mine (Defusable)" -- The name of the weapon

SWEP.Primary.Ammo = "none"
SWEP.Primary.Delay = 1.25
SWEP.Primary.Automatic = false
SWEP.Primary.DefaultClip = 5
SWEP.Primary.ClipSize = 10
SWEP.Secondary.Delay = 0.5
SWEP.FiresUnderwater = false

SWEP.Satchels = {
	Start = {},
	Tripmines = {}
}
SWEP.CurrentGroup = "Start"

SWEP.HoldType = "slam"
SWEP.ViewModel = Model("models/weapons/v_slam.mdl")
SWEP.WorldModel	= Model("models/weapons/w_slam.mdl")

-- Sounds
local SatchelSound = Sound("weapons/slam/throw.wav")
local TripmineSound = Sound("weapons/slam/mine_mode.wav")
local DetonatorSound = Sound("weapons/c4/c4_beep1.wav")

local NONE, SATCHEL, TRIPMINE = 0, 1, 2 -- the three possible animation states of the SLAM

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "ActiveSatchel")
end

function SWEP:Initialize()
	self.State = NONE
	self:SetActiveSatchel(0)
end

function SWEP:PrimaryAttack()
	if (self:CanPrimaryAttack() and self:GetNextPrimaryFire() <= CurTime()) then
		self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
		self:SetNextSecondaryFire(CurTime() + self.Primary.Delay)

		if (self.State == SATCHEL) then
			self:ThrowSatchel()
		else
			self:StickTripmine()
		end
	end
end

function SWEP:ThrowSatchel()
	local owner = self:GetOwner()
	if (SERVER and IsValid(owner)) then
		local slam = ents.Create("slam_satchel_yolo")
		if (IsValid(slam)) then
			if (self:GetActiveSatchel() > 0) then
				self:AnimateAttack(ACT_SLAM_THROW_THROW, ACT_SLAM_THROW_THROW2, SatchelSound, 1)
			else
				self:AnimateAttack(ACT_SLAM_THROW_THROW_ND, ACT_SLAM_THROW_THROW_ND2, SatchelSound, 1)
			end

			local src = owner:GetShootPos()
			local ang = owner:GetAimVector()
			local vel = owner:GetVelocity()
			local throw = vel + ang * 200

			slam:SetPos(src + ang * 10)
			slam:SetPlacer(owner)
			slam:Spawn()

			local phys = slam:GetPhysicsObject()
			if (IsValid(phys)) then
				phys:Wake()
				phys:SetVelocity(throw)
			end

			self.Satchels[self.CurrentGroup] = self.Satchels[self.CurrentGroup] or {}
			table.insert(self.Satchels[self.CurrentGroup], slam)


			timer.Simple(0.1, function()
				hook.Run("SEBRP.MinePlaced", owner, slam:EntIndex(), self.CurrentGroup)

				net.Start("slam_yolo")
				net.WriteEntity(slam)
				net.WriteEntity(self)
				net.WriteString(self.CurrentGroup)
				net.Send(owner)
			end)
		end
		owner:SetAnimation(PLAYER_ATTACK1)
	end
end

function SWEP:StickTripmine()
	local owner = self:GetOwner()
	if (SERVER and IsValid(owner)) then
		local ignore = {owner, self}
		local spos = owner:GetShootPos()
		local epos = spos + owner:GetAimVector() * 42

		local tr = util.TraceLine({ start = spos, endpos = epos, filter = ignore, mask = MASK_SOLID })
		if (tr.HitWorld) then
			local slam = ents.Create("slam_tripmine_yolo")
			if (IsValid(slam)) then
				local tr_ent = util.TraceEntity({ start = spos, endpos = epos, filter = ignore, mask = MASK_SOLID }, slam)
				if (tr_ent.HitWorld) then
					if (self:GetActiveSatchel() > 0) then
						self:AnimateAttack(ACT_SLAM_STICKWALL_ATTACH, ACT_SLAM_STICKWALL_ATTACH2, TripmineSound, 1)
					else
						self:AnimateAttack(ACT_SLAM_TRIPMINE_ATTACH, ACT_SLAM_TRIPMINE_ATTACH2, TripmineSound, 1)
					end

					local ang = tr_ent.HitNormal:Angle()
					ang.p = ang.p + 90

					slam:SetPos(tr_ent.HitPos + (tr_ent.HitNormal * 3))
					slam:SetAngles(ang)
					slam:SetPlacer(owner)
					slam:Spawn()

					table.insert(self.Satchels["Tripmines"], slam)

					timer.Simple(0.1, function()
						hook.Run("SEBRP.MinePlaced", owner, slam:EntIndex(), "Tripmines")

						net.Start("slam_yolo")
						net.WriteEntity(slam)
						net.WriteEntity(self)
						net.WriteString("Tripmines")
						net.Send(owner)
					end)
				end
			end
		end
		owner:SetAnimation(PLAYER_ATTACK1)
	end
end

function SWEP:AnimateAttack(animation1, animation2, sound, newSatchel)
	self:SendWeaponAnim(animation1)
	local holdup = self:GetOwner():GetViewModel():SequenceDuration()

	timer.Simple(holdup * 0.6, function()
		if (IsValid(self)) then
			self:EmitSound(sound)
		end
	end)
	timer.Simple(holdup, function()
		if (IsValid(self)) then
			self:SendWeaponAnim(animation2)
		end
	end)
	timer.Simple(holdup + 0.1, function()
		if (IsValid(self)) then
			self:TakePrimaryAmmo(1)
			self:ChangeActiveSatchel(newSatchel)
		end
	end)
end

function SWEP:ChangeActiveSatchel(amount)
	if (IsValid(self)) then
		self:SetActiveSatchel(self:GetActiveSatchel() + amount)
		self:Deploy()
	end
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	if (SERVER and self:GetActiveSatchel() > 0 and self:GetNextSecondaryFire() <= CurTime() and IsValid(owner)) then
		self:SetNextPrimaryFire(CurTime() + self.Secondary.Delay)
		self:SetNextSecondaryFire(CurTime() + self.Secondary.Delay)
		if (self.State == SATCHEL) then
			self:SendWeaponAnim(ACT_SLAM_THROW_DETONATE)
		elseif (self.State == TRIPMINE) then
			self:SendWeaponAnim(ACT_SLAM_STICKWALL_DETONATE)
		else
			self:SendWeaponAnim(ACT_SLAM_DETONATOR_DETONATE)
		end
		self:EmitSound(DetonatorSound)

		local activated = {}
		for _, slam in pairs(self.Satchels[self.CurrentGroup]) do
			if (slam and IsValid(slam) and slam:IsActive()) then
				slam:StartExplode(true)
				table.insert(activated, slam:EntIndex())
			end
		end
		if (table.Count(activated) > 0) then
			hook.Run("SEBRP.TripmineTriggered", owner, activated, self.CurrentGroup)
		end

		self:Deploy()
	end
end

function SWEP:CanAttachSLAM()
	local result = false

	if (IsValid(self)) then
		local owner = self:GetOwner()

		if (IsValid(owner)) then
			local ignore = {owner, self}
			local spos = owner:GetShootPos()
			local epos = spos + owner:GetAimVector() * 42
			local tr = util.TraceLine({start = spos, endpos = epos, filter = ignore, mask = MASK_SOLID})

			result = tr.HitWorld
		end
	end

	return result
end

function SWEP:ChangeAnimation()
	if (IsValid(self:GetOwner()) and self:GetOwner():GetActiveWeapon() == self) then
		if (self:CanAttachSLAM()) then
			if (self.State == SATCHEL) then
				if (self:GetActiveSatchel() > 0) then
					self:SendWeaponAnim(ACT_SLAM_THROW_TO_STICKWALL)
				else
					self:SendWeaponAnim(ACT_SLAM_THROW_TO_TRIPMINE_ND)
				end
				self.State = TRIPMINE
			elseif (self.State == NONE) then
				if (self:GetActiveSatchel() > 0) then
					self:SendWeaponAnim(ACT_SLAM_DETONATOR_THROW_DRAW)
					self.State = SATCHEL
				else
					self:SendWeaponAnim(ACT_SLAM_TRIPMINE_DRAW)
					self.State = TRIPMINE
				end
			end
		elseif (self:Clip1() > 0) then
			if (self.State == TRIPMINE) then
				if (self:GetActiveSatchel() > 0) then
					self:SendWeaponAnim(ACT_SLAM_STICKWALL_TO_THROW)
				else
					self:SendWeaponAnim(ACT_SLAM_STICKWALL_TO_THROW_ND)
				end
			elseif (self.State == NONE) then
				if (self:GetActiveSatchel() > 0) then
					self:SendWeaponAnim(ACT_SLAM_DETONATOR_THROW_DRAW)
				else
					self:SendWeaponAnim(ACT_SLAM_THROW_ND_DRAW)
				end
			end
			self.State = SATCHEL
		else
			self:SendWeaponAnim(ACT_SLAM_DETONATOR_DRAW)
		end
	end
end

function SWEP:Deploy()
	if ((self:GetActiveSatchel() <= 0) and self:Clip1() == 0) then
		self:Remove()
	else
		self.State = NONE
		self:ChangeAnimation()
	end
	return true
end