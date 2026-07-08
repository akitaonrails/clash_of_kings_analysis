local AbstractSummary = Drequire("game.power.AbstractSummary")

local DragonCrystalSummaryNew = class("DragonCrystalSummaryNew", AbstractSummary)

function DragonCrystalSummaryNew:ctor()
    self.super.ctor(self, "WithLord_DragonCrystalNew")
    self.m_data = {}
end

function DragonCrystalSummaryNew:parseData(tbl)
    
end

function DragonCrystalSummaryNew:summaryPower(id, type, level)
    local data = {}
    table.insert(data, {
        dg_id = id,
        dg_type = type,
        dg_level = level
    })
    return self:summary(data)
end

function DragonCrystalSummaryNew:summary(data)
    return self:_summary(data)
end

return DragonCrystalSummaryNew