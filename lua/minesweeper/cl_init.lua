local flag = Material("icon16/flag_red.png")
local mine = Material("icon16/bomb.png")
local color_blue = Color(0, 0, 255)
local color_green = Color(0, 255, 0)
local color_red = Color(255, 0, 0)
local color_purple = Color(197, 0, 197)
local color_orange = Color(255, 128, 0)
local color_turquoise = Color(0, 255, 255)
local color_gray = Color(128, 128, 128)
local color_black = Color(0, 0, 0)
local color_white = Color(255, 255, 255)

local function color_number(num)
    if num == 1 then
        return color_blue
    elseif num == 2 then
        return color_green
    elseif num == 3 then
        return color_red
    elseif num == 4 then
        return color_purple
    elseif num == 5 then
        return color_orange
    elseif num == 6 then
        return color_turquoise
    elseif num == 7 then
        return color_gray
    elseif num == 8 then
        return color_black
    end

    return color_white
end

function draw.Circle( x, y, radius, seg )
    local cir = {}

    table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
    for i = 0, seg do
        local a = math.rad( ( i / seg ) * -360 )
        table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )
    end

    local a = math.rad( 0 ) // This is needed for non absolute segment counts
    table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )

    surface.DrawPoly( cir )
end

local PANEL = {}

function PANEL:Init()
    self:SetSize(ScrW() * 0.8, ScrH() * 0.7)
    self:MakePopup()
    self:Center()

    self.start_time = os.time()
    self.found_mines = 0
    self.mines = 0
    self.width = 0
    self.height = 0
    self.gameid = 0
    self.field = {}

    self.header = vgui.Create("EditablePanel", self)
    self.header:Dock(TOP)
    self.header:SetTall(50)
    self.header.Paint = function(_pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(61, 61, 61, 102))
    end

    self.header.close = vgui.Create("DButton", self.header)
    self.header.close:Dock(RIGHT)
    self.header.close:SetText("")
    self.header.close:SetWide(50)
    self.header.close.DoClick = function()
        hook.Run("Minesweeper:ClosedUI", self.gameid)

        net.Start("Minesweeper:CloseGame")
        net.WriteUInt(self.gameid, 8)
        net.SendToServer()
        self:Remove()
    end
    self.header.close.Paint = function(_pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(200, 0, 0))
        surface.SetDrawColor(255, 255, 255)
        surface.DrawLine(10, 10, w - 10, h - 10)
        surface.DrawLine(w - 10, 10, 10, h - 10)
    end

    self.header.time = vgui.Create("Panel", self.header)
    self.header.time:Dock(RIGHT)
    self.header.time.Paint = function(_pnl, w, h)
        draw.SimpleText("Zeit: " .. os.date("%M:%S",os.time() - self.start_time), "Trebuchet24", w / 2, h / 2, Color(179, 238, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.header.mines = vgui.Create("Panel", self.header)
    self.header.mines:Dock(RIGHT)
    self.header.mines.Paint = function(_pnl, w, h)
        draw.SimpleText("Minen: " .. self.found_mines .. "/" .. self.mines, "Trebuchet24", w / 2, h / 2, Color(83, 250, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.header.title = vgui.Create("DLabel", self.header)
    self.header.title:Dock(FILL)
    self.header.title:SetText("Minesweeper")
    self.header.title:SetFont("Trebuchet24")
    self.header.title:SetContentAlignment(5)

    hook.Add("Minesweeper:CloseGame", self, function(_s, gameid, w, h)
        if self.gameid == gameid then
            self:Lost(w, h)
        end
    end)

    hook.Add("Minesweeper:Click", self, function(_t, gameid, value)
        if self.gameid == gameid then
            self:SetField(value)
        end
    end)

    self.body = vgui.Create("Panel", self)
    self.body:Dock(FILL)
    self.body.Paint = function(_pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(61, 61, 61))
    end
end

function PANEL:Setup(width, height, mines, gameid, opened_fields)
    self.requested = {}
    self.gameid = gameid
    self.width = width
    self.height = height
    self.mines = mines

    for i = 0, self.width do
        self.field[i] = {}
        for j = 0, self.height do
            self.field[i][j] = -1 // unknown
        end
    end

    for _, v in ipairs(opened_fields or {}) do
        self.field[v.x][v.y] = v.value
    end

    self.header.title:SetText("Minesweeper - " .. self.width + 1 .. "x" .. self.height + 1 .. " - " .. self.mines .. " Mines")

    self.body.frame = vgui.Create("Yolo.ScalableFrame", self.body)
    self.body.frame:Dock(FILL)
    self.body.frame:SetZoomToMousePointer(false)
    self.body.frame:SetDrawMaterialBackground(false)
    self.body.frame:SetAllowChildrenMove(false)

    self.body.frame.RenderUnder = function(_pnl, w, h)
        local r_w, r_h = self.width + 1, self.height + 1
        local box_len = math.Round(math.min(w * .8 / r_w, h * .8 / r_h))

        local start_pos = {x = (w - box_len * r_w) * .5, y = (h - box_len * r_h) * .5}
        local end_pos = {x = start_pos.x + box_len * r_w, y = start_pos.y + box_len * r_h}

        surface.SetDrawColor(211, 208, 208)

        for i = 0, r_w do
            surface.DrawLine(start_pos.x + i * box_len, start_pos.y, start_pos.x + i * box_len, end_pos.y)
        end
        for i = 0, r_h do
            surface.DrawLine(start_pos.x, start_pos.y + i * box_len, end_pos.x, start_pos.y + i * box_len)
        end

        for i = 0, r_w * r_h - 1 do
            local x = i % r_w
            local y = math.floor(i / r_w)

            if self.field[x][y] == -3 then
                // Mine
                surface.SetDrawColor(211, 208, 208)
                surface.DrawRect(start_pos.x + x * box_len + 2, start_pos.y + y * box_len + 2, box_len - 3, box_len - 3)

                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(mine)
                local half_box_len = (box_len - 3) / 2
                surface.DrawTexturedRect(start_pos.x + x * box_len + (box_len - half_box_len) / 2, start_pos.y + y * box_len + (box_len - half_box_len) / 2, half_box_len, half_box_len)
            elseif self.field[x][y] == -2 then
                // Flag
                surface.SetDrawColor(211, 208, 208)
                surface.DrawRect(start_pos.x + x * box_len + 2, start_pos.y + y * box_len + 2, box_len - 3, box_len - 3)

                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(flag)
                local half_box_len = (box_len - 3) / 2
                surface.DrawTexturedRect(start_pos.x + x * box_len + (box_len - half_box_len) / 2, start_pos.y + y * box_len + (box_len - half_box_len) / 2, half_box_len, half_box_len)
            elseif self.field[x][y] == -1 then
                // Unknown
                surface.SetDrawColor(211, 208, 208)
                surface.DrawRect(start_pos.x + x * box_len + 2, start_pos.y + y * box_len + 2, box_len - 3, box_len - 3)
            elseif self.field[x][y] == 0 then
                // Empty
                surface.SetDrawColor(78, 78, 78)
                surface.DrawRect(start_pos.x + x * box_len + 2, start_pos.y + y * box_len + 2, box_len - 3, box_len - 3)
            else
                // Draw Number
                draw.SimpleText(self.field[x][y], "Trebuchet24", start_pos.x + x * box_len + box_len / 2, start_pos.y + y * box_len + box_len / 2, color_number(self.field[x][y]), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    self.body.frame.RenderOver = function(pnl, _w, _h)
        // Draw a Circle where the mouse is
        local mouse_x, mouse_y = input.GetCursorPos()
        local field_x, field_y = pnl.Canvas:ScreenToLocal(mouse_x, mouse_y)

        surface.SetDrawColor( 255, 0, 0, 125)
        draw.NoTexture()
        draw.Circle( field_x, field_y, 25, 25)
    end

    self.body.frame.DoClick = function(pnl, key)
        local w, h = pnl.Canvas:GetSize()
        local r_w, r_h = self.width + 1, self.height + 1
        local box_len = math.Round(math.min(w * .8 / r_w, h * .8 / r_h))
        local start_pos = {x = (w - box_len * r_w) * .5, y = (h - box_len * r_h) * .5}

        local mouse_x, mouse_y = pnl.Canvas:ScreenToLocal(input.GetCursorPos())
        local field_x = math.floor((mouse_x - start_pos.x) / box_len)
        local field_y = math.floor((mouse_y - start_pos.y) / box_len)

        if field_x < 0 or field_x > self.width or field_y < 0 or field_y > self.height then return end

        if key == MOUSE_LEFT then
            self:Click(field_x, field_y)
        elseif key == MOUSE_RIGHT then
            self:Flag(field_x, field_y)
        end
    end
end

function PANEL:PerformLayout(w, _h)
    self.header.mines:SetWide(w * 0.25)
    self.header.time:SetWide(w * 0.15)
end

function PANEL:Paint(w, h)
    draw.RoundedBox(0, 0, 0, w, h, Color(39, 39, 39))
end

function PANEL:MultiClick(tbl)

    if self.end_time then return end

    if timer.Exists("Minesweeper:MultiClick") then
        table.Add(self.waiting, tbl)
        return
    end

    self.waiting = tbl
    timer.Create("Minesweeper:MultiClick", 0.1, 1, function()
        local send_tbl = {}
        if not self or not self.waiting then return end
        for _, v in ipairs(self.waiting) do
            if self.field[v[1]][v[2]] == -2 then
                self:Flag(v[1], v[2]) // remove flag on click
            end
            if self.requested[v[1]] and self.requested[v[1]][v[2]] then continue end
            self.requested[v[1]] = self.requested[v[1]] or {}
            self.requested[v[1]][v[2]] = true
            table.insert(send_tbl, {v[1], v[2]})
        end

        if #send_tbl == 0 then return end

        net.Start("Minesweeper:Clicks")
        net.WriteUInt(self.gameid, 8)
        net.WriteUInt(#send_tbl, 8)
        for _, v in ipairs(send_tbl) do
            net.WriteUInt(v[1], 10)
            net.WriteUInt(v[2], 10)
        end
        net.SendToServer()

        self.waiting = {}
    end)
end

function PANEL:Click(x, y)

    if self.end_time then return end

    if self.field[x][y] == -2 then self:Flag(x, y) return end // remove flag on click
    if self.field[x][y] != -1 then self:Reveal(x, y) return end // check if we know sth more about its neighbours
    if self.requested[x] and self.requested[x][y] then return end // already requested

    self.requested[x] = self.requested[x] or {}
    self.requested[x][y] = true

    net.Start("Minesweeper:Click")
    net.WriteUInt(self.gameid, 8)
    net.WriteUInt(x, 10)
    net.WriteUInt(y, 10)
    net.SendToServer()
end

function PANEL:Flag(x, y)

    if self.end_time then return end

    if self.field[x][y] == -2 then // remove flag
        self.found_mines = self.found_mines - 1
        self.field[x][y] = -1
        return
    end

    if self.field[x][y] != -1 then return end // dont flag known field

    self.field[x][y] = -2 // position is flagged
    self.found_mines = self.found_mines + 1

    self:CheckWin()
end

function PANEL:SetField(value)
    local x, y, val = unpack(value)

    if self.field[x][y] == -1 then
        self.field[x][y] = val
    elseif self.field[x][y] == -2 then
        self:Flag(x, y) // shouldnt happen, but could be used in future implementation
        self.field[x][y] = val
    else
        return
    end

    self:Reveal(x, y)
end

function PANEL:Reveal(x, y)
    local flags_around = 0
    local to_reveal = {}
    for edgeX = -1, 1 do
        for edgeY = -1, 1 do
            if x + edgeX < 0
                or x + edgeX > self.width
                or y + edgeY < 0
                or y + edgeY > self.height
            then continue end // out of bounds

            if self.field[x + edgeX][y + edgeY] == -2 then // flag
                flags_around = flags_around + 1
            elseif self.field[x + edgeX][y + edgeY] == -1 then // unknown
                table.insert(to_reveal, {x + edgeX, y + edgeY})
            end
        end
    end

    if self.field[x][y] == flags_around then
        self:MultiClick(to_reveal)
    end

    self:CheckWin()
end

function PANEL:CheckWin()

    if self.end_time then return end

    local not_opened = 0
    // count how many fields are not opened
    for i = 0, self.width do
        for j = 0, self.height do
            if self.field[i][j] == -1 then
                not_opened = not_opened + 1
            end
        end
    end

    if not_opened + self.found_mines == self.mines then
        self:Win()
    end
end

function PANEL:Win()
    self.end_time = os.time()
    self.header.mines:Remove()
    self.header.time:Remove()
    self.header.title:SetText("Du hast gewonnen!\nSchließe Fenster ...")
    self.header.title:SetTextColor(Color(0, 200, 0))

    timer.Simple(10, function()
        if IsValid(self) then
            self:Remove()
        end
    end)

    net.Start("Minesweeper:Win")
    net.WriteUInt(self.gameid, 8)
    net.SendToServer()

    hook.Run("Minesweeper:Win", self.gameid, {self.mines, self.width, self.height}, self.end_time - self.start_time)
end

function PANEL:Lost(x, y)
    self.end_time = os.time()
    self.header.mines:Remove()
    self.header.time:Remove()
    self.header.title:SetText("Du hast verloren!\nSchließe Fenster ...")
    self.header.title:SetTextColor(Color(200, 0, 0))

    timer.Simple(15, function()
        if IsValid(self) then
            self:Remove()
        end
    end)

    self.field[x][y] = -3 // mine

    hook.Run("Minesweeper:Lost", self.gameid, {self.mines, self.width, self.height}, self.end_time - self.start_time, x, y)
end

vgui.Register("Minesweeper", PANEL, "EditablePanel")

net.Receive("Minesweeper:OpenGame", function()
    local data = net.ReadFieldInfo()

    local minesweeper = vgui.Create("Minesweeper")
    minesweeper:Setup(data.w, data.h, data.mines, data.gameid, data.opened_fields)

    hook.Run("Minesweeper:OpenGame", data)
end)

net.Receive("Minesweeper:CloseGame", function()
    local gameid = net.ReadUInt(8)
    local bomb_x, bomb_y = net.ReadUInt(10), net.ReadUInt(10)

    hook.Run("Minesweeper:CloseGame", gameid, bomb_x, bomb_y)
end)

net.Receive("Minesweeper:Click", function()
    local gameid = net.ReadUInt(8)
    local value = net.ReadUInt(4)
    local x = net.ReadUInt(10)
    local y = net.ReadUInt(10)

    hook.Run("Minesweeper:Click", gameid, {x, y, value})
end)