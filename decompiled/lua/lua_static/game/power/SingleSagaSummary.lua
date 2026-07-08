local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleSagaSummary = class("SingleSagaSummary", AbstractSummary)

function SingleSagaSummary:ctor()
    self.super.ctor(self, "All_Saga")
    self.m_data = {}
end

function SingleSagaSummary:parseData(tbl)
    
end

function SingleSagaSummary:summaryPower(id, lv)
    local data = {}
    table.insert(data, {
        science_id = id,
        science_lv = lv
    })
    return self:summary(data)
end

function SingleSagaSummary:summary(data)
    return self:_summary(data)
end

return SingleSagaSummary