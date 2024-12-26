MineSweeper = MineSweeper or {}
MineSweeper.Version = "1.0.0"

function net.SendFieldInfo(data)
    net.WriteUInt(data.gameid, 8)
    net.WriteUInt(data.w, 10)
    net.WriteUInt(data.h, 10)
    net.WriteUInt(data.mines, 14)

    if data.opened_fields then
        net.WriteUInt(#data.opened_fields, 14)
        for i = 1, #data.opened_fields do
            net.WriteUInt(data.opened_fields[i].x, 10)
            net.WriteUInt(data.opened_fields[i].y, 10)
            net.WriteUInt(data.opened_fields[i].value, 5)
        end
    else
        net.WriteUInt(0, 14)
    end
end

function net.ReadFieldInfo()
    local fielddata = {}
    fielddata.gameid = net.ReadUInt(8)
    fielddata.w = net.ReadUInt(10)
    fielddata.h = net.ReadUInt(10)
    fielddata.mines = net.ReadUInt(14)

    local opened_fields = net.ReadUInt(14)
    if opened_fields > 0 then
        fielddata.opened_fields = {}
        for _i = 1, opened_fields do
            local field = {}
            field.x = net.ReadUInt(10)
            field.y = net.ReadUInt(10)
            field.value = net.ReadUInt(5)
            table.insert(fielddata.opened_fields, field)
        end
    end

    return fielddata
end

if SERVER then
    AddCSLuaFile("minesweeper/cl_init.lua")
    include("minesweeper/init.lua")
else
    include("minesweeper/cl_init.lua")
end