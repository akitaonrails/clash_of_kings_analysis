local AbstractSummary = Drequire("game.power.AbstractSummary")

local TacticsBookSummary = class("TacticsBookSummary", AbstractSummary)

function TacticsBookSummary:ctor()
    self.super.ctor(self, "WithHero_TacticsBook")
    self.m_data = {}
end

function TacticsBookSummary:parseData(tbl)
    
end

function TacticsBookSummary:summaryPower(id, lv)
    local data = {}
    table.insert(data, {
        tacics_id = id,
        level = lv
    })
    return self:summary(data)
end

function TacticsBookSummary:summary(data)
    return self:_summary(data)
end

return TacticsBookSummary