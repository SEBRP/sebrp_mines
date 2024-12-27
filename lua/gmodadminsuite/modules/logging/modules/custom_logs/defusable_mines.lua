/*
    Formatting Options (usage: MODULE:Log("{1} blabla", GAS.Logging:FormatPlayer(ply)) )
        GAS.Logging:FormatPlayer(ply)                       // gibt extra Infos zum Spieler (HP usw)
        GAS.Logging:FormatUsergroup(usergroup)              // färbt nach voreingestellter Farbe ein
        GAS.Logging:FormatEntity(ent)                       // gibt extra Infos zum Entity (Owner usw)
        GAS.Logging:FormatProp(model_or_ent)                // gibt extra Infos zum Prop (modelpfad usw)
        GAS.Logging:FormatVehicle(ent, no_driver)           // gibt extra Infos zum Vehicle (driver usw)
        GAS.Logging:FormatTeam(team_index)                  // ("team" glua library) farbe und name usw
        GAS.Logging:FormatMoney(amnt)                       // mit $ und farbe
        GAS.Logging:FormatWeapon(wep)                       // gibt extra Infos zur Waffe (Ammo usw)
        GAS.Logging:FormatAmmo(ammo_name)                   // gibt extra Infos zur Munition (AmmoType usw)
        GAS.Logging:FormatDamage(dmginfo)                   // gibt extra Infos zum Schaden (Typ usw)
        GAS.Logging:FormatCountry(country)                  // gibt extra Flagge / beispiel in den Player Connect Logs
        GAS.Logging:Escape(str)                             // escaped den Text wie unpack oder concat
        GAS.Logging:Highlight(str)                          // färbt den Text in der Highlight Farbe ein

GAS.Logging:CreateMODULE(
    infos: table
            [1] = category
            [2] = name
            [3] = color (optional)
    hooks: table
            [hook_name] = function(MODULE, ...) end
    setup: function() end(optional)
            return false to cancel adding the hooks
)

GAS.Logging:CreateMODULE({
    "Player Events",
    "Connections",
    Color(0,255,0)
}, {
    ["PlayerInitialSpawn"] = function(MODULE, ...)
        MODULE:Log(GAS.Logging:FormatPlayer(ply) .. ": " .. GAS.Logging:Highlight("[OOC]") .. " " .. GAS.Logging:Escape(args))
    end,
    ["player_connect"] = function(MODULE, ...)
end
}, function()
    gameevent.Listen("player_connect")
    return true
end)

*/

GAS.Logging:CreateMODULE({
    "Player Events",
    "Connections",
    Color(0,255,0)
}, {
    ["PlayerInitialSpawn"] = function(MODULE, ply, ...)
        MODULE:Log(GAS.Logging:FormatPlayer(ply) .. ": " .. GAS.Logging:Highlight("[OOC]") .. " " .. GAS.Logging:Escape(args))
    end,
}, function()
    return true
end)