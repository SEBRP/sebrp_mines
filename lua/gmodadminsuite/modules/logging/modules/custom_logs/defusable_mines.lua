/*
    GAS.Logging:FormatPlayer(ply)                       // gibt extra Infos zum Spieler (HP usw)
    GAS.Logging:FormatEntity(ent)                       // gibt extra Infos zum Entity (Owner usw)
    GAS.Logging:FormatWeapon(wep)                       // gibt extra Infos zur Waffe (Ammo usw)
    GAS.Logging:FormatDamage(dmginfo)                   // gibt extra Infos zum Schaden (Typ usw)
    GAS.Logging:Highlight(str)                          // färbt den Text in der Highlight Farbe ein
*/

// Schaden/Explosion
GAS.Logging:CreateMODULE({
    "SEBRP Mines",
    "Damage",
    Color(255,145,0)
}, {
    ["EntityTakeDamage"] = function(MODULE, target, dmginfo)
        local mine_ent = dmginfo:GetInflictor()
        if not (IsValid(mine_ent) and IsValid(target)) then return end
        if not (mine_ent.IsSEBRPMine or target.IsSEBRPMine) then return end

        local start_str = GAS.Logging:FormatEntity(dmginfo:GetAttacker()) .. " mit " .. GAS.Logging:FormatEntity(mine_ent)
        if mine_ent.IsSEBRPMine then
            start_str = GAS.Logging:Highlight(mine_ent:EntIndex()) .. " von " .. GAS.Logging:FormatPlayer(dmginfo:GetAttacker())
            if mine_ent.IsTripmine then
                start_str = "Die Lasermine " .. start_str
            else
                start_str = "Die Mine " .. start_str
            end
        end

        local target_str = GAS.Logging:FormatEntity(target) .. " " .. dmginfo:GetDamage() ..  " Schaden zugefügt."
        if target.IsSEBRPMine then
            target_str = " die Mine " .. GAS.Logging:Highlight(target:EntIndex()) .. " ausgelöst."
        end

        if mine_ent:EntIndex() == target:EntIndex() then
            return
        end

        MODULE:Log(start_str .. " hat " .. target_str)
    end,
})

// Defused
// Defused Fail
// Generiertes MineSweeper Spielfeld
GAS.Logging:CreateMODULE({
    "SEBRP Mines",
    "Defusion",
    Color(255,145,0)
}, {
    ["SEBRP.DefusionStart"] = function(MODULE, ply, ent)
        MODULE:Log(GAS.Logging:FormatEntity(ent) .. " | " .. GAS.Logging:FormatPlayer(ply) .. " versucht die Mine " .. GAS.Logging:Highlight(ent:EntIndex()) .. " zu entschärfen.")
    end,
    ["SEBRP.MineDefused"] = function(MODULE, ply, placer, ent)
        MODULE:Log(GAS.Logging:FormatEntity(ent) .. " | " .. GAS.Logging:FormatPlayer(ply) .. " hat die Mine " .. GAS.Logging:Highlight(ent:EntIndex()) .. " von " .. GAS.Logging:FormatPlayer(placer) .. " erfolgreich entschärft.")
    end,
    ["SEBRP.MineDefusionFail"] = function(MODULE, ply, placer, ent)
        MODULE:Log(GAS.Logging:FormatEntity(ent) .. " | " .. GAS.Logging:FormatPlayer(ply) .. " hat versucht die Mine " .. GAS.Logging:Highlight(ent:EntIndex()) .. " von " ..
            GAS.Logging:FormatPlayer(placer) .. " zu entschärfen, ist jedoch gescheitert und hat sie ausgelöst.")
    end,
    ["SEBRP.GeneratedGame"] = function(MODULE, ent, game)
        MODULE:Log(GAS.Logging:FormatEntity(ent) .. " | " .. "Für die Mine " .. GAS.Logging:Highlight(ent:EntIndex()) .. " wurde ein MineSweeper Spielfeld generiert: " .. GAS.Logging:Highlight(game.uuid))
    end,
})

// Platziert
// Tripmines Toggle via Swep
GAS.Logging:CreateMODULE({
    "SEBRP Mines",
    "Placement",
    Color(255,145,0)
}, {
    ["SEBRP.MinePlaced"] = function(MODULE, ply, ent, group)
        MODULE:Log(GAS.Logging:FormatEntity(ent) .. " | " .. GAS.Logging:FormatPlayer(ply) .. " hat eine Mine " .. GAS.Logging:Highlight(ent:EntIndex()) .. " mit der Gruppe " .. GAS.Logging:Highlight(group) .. " platziert.")
    end,
    ["SEBRP.TripmineToggled"] = function(MODULE, ply, changes)
        local changes_str = ""
        for _k,v in pairs(changes) do
            changes_str = changes_str .. GAS.Logging:FormatEntity(v[1]) .. " " .. GAS.Logging:Highlight(v[1]:EntIndex()) .. " (" .. GAS.Logging:Highlight(v[2] and "aktiviert" or "deaktiviert") .. "), "
        end
        MODULE:Log(GAS.Logging:FormatPlayer(ply) .. " hat die folgenden Modi von Tripmines geändert: " .. changes_str)
    end,
    ["SEBRP.MineExploded"] = function(MODULE, ply, ent_index)
        MODULE:Log("Die Mine " .. GAS.Logging:Highlight(ent_index) .. " von " .. GAS.Logging:FormatPlayer(ply) .. " ist explodiert.")
    end,
    ["SEBRP.MineTriggered"] = function(MODULE, triggerer, placer, ent_index)
        MODULE:Log(GAS.Logging:FormatPlayer(triggerer) .. " hat die Lasermine " .. GAS.Logging:Highlight(ent_index) .. " von " .. GAS.Logging:FormatPlayer(placer) .. " ausgelöst.")
    end,
    ["SEBRP.TripmineTriggered"] = function(MODULE, ply, changes, group)
        local changes_str = ""
        for _k,v in pairs(changes) do
            changes_str = changes_str .. GAS.Logging:Highlight(v) .. ", "
        end
        MODULE:Log(GAS.Logging:FormatPlayer(ply) .. " hat die Minen der Gruppe " .. GAS.Logging:Highlight(group) .. " ausgelöst per Fernsteuerung: " .. changes_str)
    end,
})