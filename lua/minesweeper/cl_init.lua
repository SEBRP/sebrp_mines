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
    self.header.Paint = function(pnl, w, h)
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
    self.header.close.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(200, 0, 0))
        surface.SetDrawColor(255, 255, 255)
        surface.DrawLine(10, 10, w - 10, h - 10)
        surface.DrawLine(w - 10, 10, 10, h - 10)
    end

    self.header.time = vgui.Create("Panel", self.header)
    self.header.time:Dock(RIGHT)
    self.header.time.Paint = function(pnl, w, h)
        draw.SimpleText("Zeit: " .. os.date("%M:%S",os.time() - self.start_time), "Trebuchet24", w / 2, h / 2, Color(179, 238, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.header.mines = vgui.Create("Panel", self.header)
    self.header.mines:Dock(RIGHT)
    self.header.mines.Paint = function(pnl, w, h)
        draw.SimpleText("Minen: " .. self.found_mines .. "/" .. self.mines, "Trebuchet24", w / 2, h / 2, Color(83, 250, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.header.title = vgui.Create("DLabel", self.header)
    self.header.title:Dock(FILL)
    self.header.title:SetText("Minesweeper")
    self.header.title:SetFont("Trebuchet24")
    self.header.title:SetContentAlignment(5)

    hook.Add("MineSweeper:CloseGame", self, function(s, gameid, w, h)
        if self.gameid == gameid then
            self:Lost(w, h)
        end
    end)

    hook.Add("MineSweeper:Click", self, function(t, gameid, value)
        if self.gameid == gameid then
            self:SetField(value)
        end
    end)

    self.body = vgui.Create("Panel", self)
    self.body:Dock(FILL)
    self.body.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(61, 61, 61))
    end
end

function PANEL:Setup(width, height, mines, gameid)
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
    self.header.title:SetText("Minesweeper - " .. self.width + 1 .. "x" .. self.height + 1 .. " - " .. self.mines .. " Mines")

    local square_len = math.min(self:GetWide() / (self.width + 1), (self:GetTall() - 50) / (self.height + 1))

    self:SetSize(square_len * (self.width + 1), square_len * (self.height + 1) + 50)
    self:Center()
    self.body.Paint = function(s, w, h)
        surface.SetDrawColor(61, 61, 61)
        for i = 0, self.width do
            surface.DrawLine(i * square_len, 0, i * square_len, h)
            for j = 0, self.height do
                surface.DrawLine(0, j * square_len, w, j * square_len)

                // draw the value if exists
                if self.field[i][j] == -2 then
                    draw.SimpleText("M", "Trebuchet24", i * square_len + square_len / 2, j * square_len + square_len / 2, Color(255, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                elseif self.field[i][j] == -1 then
                    draw.RoundedBox(0, i * square_len + 1, j * square_len + 1, square_len - 1, square_len - 1, Color(61, 61, 61))
                else
                    draw.SimpleText(self.field[i][j], "Trebuchet24", i * square_len + square_len / 2, j * square_len + square_len / 2, Color(0, 68, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end
        surface.DrawLine((self.width + 1) * square_len, 0, (self.width + 1) * square_len, h)
        surface.DrawLine(0, (self.height + 1) * square_len, w, (self.height + 1) * square_len)
    end

    self.body.OnMouseReleased = function(pnl, key)
        local mouse_x, mouse_y = input.GetCursorPos()
        local field_x, field_y = pnl:ScreenToLocal( mouse_x, mouse_y )
        field_x = math.floor(field_x / (pnl:GetWide() / (self.width + 1)))
        field_y = math.floor(field_y / (pnl:GetTall() / (self.height + 1)))

        if key == MOUSE_LEFT then
            self:Click(field_x, field_y)
        elseif key == MOUSE_RIGHT then
            self:Flag(field_x, field_y)
        end
    end
end

function PANEL:PerformLayout(w, h)
    self.header.mines:SetWide(w * 0.25)
    self.header.time:SetWide(w * 0.15)
end

function PANEL:Paint(w, h)
    draw.RoundedBox(0, 0, 0, w, h, Color(39, 39, 39))
end

function PANEL:MultiClick(tbl)

    if timer.Exists("Minesweeper:MultiClick") then 
        table.Add(self.waiting, tbl)
        return
    end

    self.waiting = tbl
    timer.Create("Minesweeper:MultiClick", 0.1, 1, function()
        local send_tbl = {}
        if not self or not self.waiting then return end
        for k, v in ipairs(self.waiting) do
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
        for k, v in ipairs(send_tbl) do
            net.WriteUInt(v[1], 10)
            net.WriteUInt(v[2], 10)
        end
        net.SendToServer()

        self.waiting = {}
    end)
end

function PANEL:Click(x, y)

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

    hook.Run("Minesweeper:Lost", self.gameid, {self.mines, self.width, self.height}, self.end_time - self.start_time)
end

vgui.Register("Minesweeper", PANEL, "EditablePanel")



net.Receive("Minesweeper:OpenGame", function()
    local data = net.ReadFieldInfo()

    local minesweeper = vgui.Create("Minesweeper")
    minesweeper:Setup(data.w, data.h, data.mines, data.gameid)

    hook.Run("MineSweeper:OpenGame", data)
end)

net.Receive("Minesweeper:CloseGame", function()
    local gameid = net.ReadUInt(8)
    local bomb_x, bomb_y = net.ReadUInt(10), net.ReadUInt(10)

    hook.Run("MineSweeper:CloseGame", gameid, bomb_x, bomb_y)
end)

net.Receive("Minesweeper:Click", function()
    local gameid = net.ReadUInt(8)
    local value = net.ReadUInt(4)
    local x = net.ReadUInt(10)
    local y = net.ReadUInt(10)

    hook.Run("MineSweeper:Click", gameid, {x, y, value})
end)