local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleTacticsBookSummary = class("SingleTacticsBookSummary", AbstractSummary)

function SingleTacticsBookSummary:ctor()
    self.super.ctor(self, "Single_TacticsBook")
    self.m_data = {}
end

function SingleTacticsBookSummary:parseData(tbl)
    
end

function SingleTacticsBookSummary:summaryPower(id, lv)
    local data = {}
    table.insert(data, {
        tacics_id = id,
        level = lv
    })
    return self:summary(data)
end

function SingleTacticsBookSummary:summary(data)
    return self:_summary(data)
end

return SingleTacticsBookSummary