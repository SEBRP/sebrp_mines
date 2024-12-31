util.AddNetworkString("MineSweeper:OpenGame")
util.AddNetworkString("MineSweeper:Win")
util.AddNetworkString("MineSweeper:CloseGame")
util.AddNetworkString("MineSweeper:Click")
util.AddNetworkString("MineSweeper:Clicks")

MineSweeper.Fields = {}
MineSweeper.Playing = {}

function MineSweeper:CreateField(w, h, percentage_mines)
    if not isnumber(w) or w < 1 then
        print("MineSweeper: Invalid width")
        return
    end

    if not isnumber(h) or h < 1 then
        print("MineSweeper: Invalid height")
        return
    end

    if not isnumber(percentage_mines) or percentage_mines < 0.01 or percentage_mines > 0.3 then
        print("MineSweeper: Invalid percentage_mines")
        return
    end

    local f = {}
    f.w = w - 1
    f.h = h - 1
    f.field = {}
    f.opened_fields = {}
    f.mines = math.Round(w * h * percentage_mines)

    if f.mines < 1 then
        f.mines = 1
    end

    for i = 0, f.w do
        f.field[i] = {}
        for j = 0, f.h do
            f.field[i][j] = 0
        end
    end

    local counter = 0
    while (counter < f.mines) do
        local x = math.random(0, f.w)
        local y = math.random(0, f.h)
        if (f.field[x][y] == 0) then
            f.field[x][y] = 9
            counter = counter + 1
        end
    end

    for i = 0, f.w do
        for j = 0, f.h do
            if f.field[i][j] == 9 then continue end
            for edgeX = -1, 1 do
                for edgeY = -1, 1 do
                    if i + edgeX < 0
                        or i + edgeX > f.w
                        or j + edgeY < 0
                        or j + edgeY > f.h
                    then continue end

                    if f.field[i + edgeX][j + edgeY] == 9 then
                        f.field[i][j] = f.field[i][j] + 1
                    end
                end
            end
        end
    end

    local key = tostring(f.w) .. "x" .. tostring(f.h) .. " - " .. tostring(f.mines)
    self.Fields[key] = self.Fields[key] or {}
    local id = table.insert(self.Fields[key], f)
    self.Fields[key][id].uuid = key .. " : " .. tostring(id)

    //print("Created field " .. self.Fields[key][id].uuid)
    //local border = "--"
    //for _ = 0, f.w do
    //    border = border .. "--"
    //end
    //print(border)
    //for j = 0, f.h do
    //    local str = "|"
    //    for i = 0, f.w do
    //        str = str .. f.field[i][j] .. " "
    //    end
    //    print(str .. "|")
    //end
    //print(border)

    return table.Copy(self.Fields[key][id])
end

function MineSweeper:Click(ply, gameid, w, h)
    if not (MineSweeper.Playing[ply] and MineSweeper.Playing[ply][gameid]) then return end
    if MineSweeper.Playing[ply][gameid].deleted then return end

    local f = MineSweeper.Playing[ply][gameid]

    if f.field[w][h] == 9 then
        f.end_time = os.time()
        f.deleted = true
        f.lost = true
        net.Start("MineSweeper:CloseGame")
        net.WriteUInt(gameid, 8)
        net.WriteUInt(w, 10)
        net.WriteUInt(h, 10)
        net.Send(ply)

        hook.Run("Minesweeper:Lost", ply, gameid, f)
        return
    end

    table.insert(f.opened_fields, {x = w, y = h, value = f.field[w][h]})

    // send value of field
    net.Start("MineSweeper:Click")
    net.WriteUInt(gameid, 8)
    net.WriteUInt(f.field[w][h], 4)
    net.WriteUInt(w, 10)
    net.WriteUInt(h, 10)
    net.Send(ply)

    hook.Run("Minesweeper:Click", ply, gameid, w, h, f)
end

function MineSweeper:Play(ply, w, h, mines)
    local f = MineSweeper:CreateField(w, h, mines)

    return MineSweeper:StartGame(ply, f)
end

function MineSweeper:StartGame(ply, field)
    MineSweeper.Playing[ply] = MineSweeper.Playing[ply] or {}
    field.start_time = os.time()
    field.gameid = table.insert(MineSweeper.Playing[ply], field)

    net.Start("MineSweeper:OpenGame")
    net.SendFieldInfo(field)
    net.Send(ply)

    hook.Run("Minesweeper:OpenGame", ply, field)
end

net.Receive("MineSweeper:CloseGame", function(_len, ply)
    local gameid = net.ReadUInt(8)
    print(ply:Nick() .. " closed game " .. gameid)

    MineSweeper.Playing[ply] = MineSweeper.Playing[ply] or {}
    MineSweeper.Playing[ply][gameid] = MineSweeper.Playing[ply][gameid] or {}
    MineSweeper.Playing[ply][gameid]["deleted"] = true

    hook.Run("Minesweeper:ClosedUI", ply, gameid)
end)

net.Receive("MineSweeper:Click", function(_len, ply)
    local gameid = net.ReadUInt(8)
    local w, h = net.ReadUInt(10), net.ReadUInt(10)

    MineSweeper:Click(ply, gameid, w, h)
end)

net.Receive("MineSweeper:Clicks", function(_len, ply)
    local gameid = net.ReadUInt(8)
    local count = net.ReadUInt(8) - 1
    for i = 0, count do
        local w, h = net.ReadUInt(10), net.ReadUInt(10)

        timer.Simple(.1 * i, function() MineSweeper:Click(ply, gameid, w, h) end)
    end
end)

net.Receive("MineSweeper:Win", function(_len, ply)
    local gameid = net.ReadUInt(8)

    MineSweeper.Playing[ply] = MineSweeper.Playing[ply] or {}
    if not MineSweeper.Playing[ply][gameid] then return end
    if MineSweeper.Playing[ply][gameid].deleted then return end
    MineSweeper.Playing[ply][gameid]["deleted"] = true
    MineSweeper.Playing[ply][gameid]["win"] = true

    hook.Run("Minesweeper:Win", ply, gameid, MineSweeper.Playing[ply][gameid])
end)

concommand.Add("minesweeper_play", function(ply, _cmd, args, _argSTR)
    if not IsValid(ply) then
        if #args == 3 then
            PrintTable(MineSweeper:CreateField(tonumber(args[1]), tonumber(args[2]), tonumber(args[3])))
        else
            PrintTable(MineSweeper:CreateField(34, 16, 0.19))
        end
        return
    end

    if #args != 3 then
        ply:ChatPrint("Usage: minesweeper_play <width> <height> <mines_percentage>")
        return
    end

    local w, h, mines = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
    if not w or not h or not mines then
        ply:ChatPrint("Usage: minesweeper_play <width> <height> <mines_percentage>")
        return
    end

    if w < 3 or h < 3 or mines < 0.01 or mines > 0.8 then
        ply:ChatPrint("MineSweeper: Invalid arguments")
        return
    end

    MineSweeper:Play(ply, w, h, mines)
end)