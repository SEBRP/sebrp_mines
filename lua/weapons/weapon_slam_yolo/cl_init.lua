SWEP.Slot = 5
SWEP.DrawHalos = false
SWEP.ReloadCooldown = 0
SWEP.Satchels = {}

include("shared.lua")

function SWEP:DrawHUD()
	if self.CurrentGroup == "Tripmines" then
		draw.RoundedBox(0, ScrW() / 2 - 200, ScrH() - 150, 400, 127, Color(0, 0, 0, 200))
		draw.DrawText("SLAMs: " .. self:Clip1() .. " Group: " .. self.CurrentGroup, "Trebuchet24", ScrW() / 2, ScrH() - 150, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
		draw.DrawText("Left Click: Place/Throw Tripmines", "Trebuchet24", ScrW() / 2, ScrH() - 125, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
		draw.DrawText("Right Click: Detonate Tripmines", "Trebuchet24", ScrW() / 2, ScrH() - 100, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
		draw.DrawText("Reload: Activate All Tripmines", "Trebuchet24", ScrW() / 2, ScrH() - 75, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
		draw.DrawText("Reload + Shift: Open Group Menu", "Trebuchet24", ScrW() / 2, ScrH() - 50, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
	else
		draw.RoundedBox(0, ScrW() / 2 - 200, ScrH() - 150, 400, 127, Color(0, 0, 0, 200))
		draw.DrawText("SLAMs: " .. self:Clip1() .. " Group: " .. self.CurrentGroup, "Trebuchet24", ScrW() / 2, ScrH() - 150, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
		draw.DrawText("Left Click: Place/Throw SLAM", "Trebuchet24", ScrW() / 2, ScrH() - 125, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
		draw.DrawText("Right Click: Detonate SLAMs", "Trebuchet24", ScrW() / 2, ScrH() - 100, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
		draw.DrawText("Reload: Highlight Thrown SLAMs", "Trebuchet24", ScrW() / 2, ScrH() - 75, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
		draw.DrawText("Reload + Shift: Open Group Menu", "Trebuchet24", ScrW() / 2, ScrH() - 50, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER)
	end
end

function SWEP:OpenMenu()
	local frame = vgui.Create("bVGUI.Frame")
	frame:SetSize(400, 220)
	frame:Center()
	frame:ShowFullscreenButton(false)
	frame:ShowPinButton(false)
	frame:SetTitle("SLAM Group Menu")
	frame:MakePopup()

	local drop_down = vgui.Create("bVGUI.ComboBox", frame)
	drop_down:Dock(TOP)
	drop_down:DockMargin(10, 10, 10, 0)
	drop_down:SetTall(50)
	drop_down:SetValue(self.CurrentGroup)

	for k, _ in pairs(self.Satchels) do
		drop_down:AddChoice(k)
	end

	local new = vgui.Create("bVGUI.Button", frame)
	new:Dock(TOP)
	new:DockMargin(10, 10, 10, 0)
	new:SetTall(50)
	new:SetText("New Group")
	new.DoClick = function()
		bVGUI.StringQuery("Neue Gruppe Erstellen", "Gruppe", "Gib einen Namen ein (zb Haupteingang)", function(name)
			drop_down:AddChoice(name)
			drop_down:SetValue(name)
		end)
	end

	local save = vgui.Create("bVGUI.Button", frame)
	save:Dock(TOP)
	save:DockMargin(10, 10, 10, 0)
	save:SetTall(50)
	save:SetText("Save Group")
	save.DoClick = function()
		local group = drop_down:GetValue()
		if (group == self.CurrentGroup) then
			frame:Remove()
			return
		end

		self.Satchels[group] = self.Satchels[group] or {}
		self.CurrentGroup = group
		net.Start("slam_yolo")
			net.WriteString(group)
		net.SendToServer()

		frame:Remove()
	end
end

function SWEP:Reload()
	if (self.ReloadCooldown > SysTime()) then
		return
	end
	self.ReloadCooldown = SysTime() + 5

	if input.IsKeyDown(KEY_LSHIFT) then
		self:OpenMenu()
		return
	end

	if self.CurrentGroup == "Tripmines" then return end

	self.DrawHalos = not self.DrawHalos

	local color_red = Color(255, 0, 0)
	if (self.DrawHalos) then
		hook.Add("PreDrawHalos", self, function()
			halo.Add(self.Satchels[self.CurrentGroup], color_red, 10, 10, 5, true, true )
		end)
	else
		hook.Remove("PreDrawHalos", self )
	end
end

net.Receive("slam_yolo", function()
	local slam = net.ReadEntity()
	local weapon = net.ReadEntity()
	local group = net.ReadString()

	if (IsValid(slam) and IsValid(weapon)) then
		weapon.Satchels[group] = weapon.Satchels[group] or {}
		table.insert(weapon.Satchels[group], slam)
	end
end)