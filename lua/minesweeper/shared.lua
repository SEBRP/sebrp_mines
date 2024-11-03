MineSweeper = MineSweeper or {}
MineSweeper.Version = "1.0.0"

function net.SendFieldInfo(data)
    net.WriteUInt(data.gameid, 8)
    net.WriteUInt(data.w, 10)
    net.WriteUInt(data.h, 10)
    net.WriteUInt(data.mines, 14)
end

function net.ReadFieldInfo()
    local fielddata = {}
    fielddata.gameid = net.ReadUInt(8)
    fielddata.w = net.ReadUInt(10)
    fielddata.h = net.ReadUInt(10)
    fielddata.mines = net.ReadUInt(14)
    return fielddata
end

if SERVER then
    AddCSLuaFile("minesweeper/cl_init.lua")
    include("minesweeper/init.lua")
else
    include("minesweeper/cl_init.lua")
end