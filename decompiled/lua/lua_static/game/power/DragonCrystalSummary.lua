local AbstractSummary = Drequire("game.power.AbstractSummary")

local DragonCrystalSummary = class("DragonCrystalSummary", AbstractSummary)

function DragonCrystalSummary:ctor()
    self.super.ctor(self, "WithLord_DragonCrystal")
    self.m_data = {}
end

function DragonCrystalSummary:parseData(tbl)
    
end

function DragonCrystalSummary:summaryPower(dg_id)
    local data = {}
    table.insert(data, {
        id = dg_id
    })
    return self:summary(data)
end

function DragonCrystalSummary:summary(data)
    return self:_summary(data)
end

return DragonCrystalSummary