local AbstractSummary = Drequire("game.power.AbstractSummary")

local MagicWeaponSummary = class("MagicWeaponSummary", AbstractSummary)

function MagicWeaponSummary:ctor()
    self.super.ctor(self, "All_Magic_Weapon")
    self.m_data = {}
end

function MagicWeaponSummary:parseData(tbl)
    
end

function MagicWeaponSummary:summaryWeapon(levelId)
    local data = {}
    table.insert(data, {
        id = levelId
    })
    return self:summary(data)
end

function MagicWeaponSummary:summaryRune(type, level)
    local data = {}
    table.insert(data, {
        upgrade_type = type,
        level = level
    })
    return self:summary(data)
end

function MagicWeaponSummary:summary(data)
    return self:_summary(data)
end

return MagicWeaponSummary