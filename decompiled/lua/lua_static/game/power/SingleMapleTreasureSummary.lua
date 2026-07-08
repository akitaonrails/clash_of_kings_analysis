local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleMapleTreasureSummary = class("SingleMapleTreasureSummary", AbstractSummary)

function SingleMapleTreasureSummary:ctor()
    self.super.ctor(self, "Single_maple_treasure")
    self.m_data = {}
end

function SingleMapleTreasureSummary:parseData(tbl)
    
end

function SingleMapleTreasureSummary:summaryPower(baseId, lv)
    local data = {}
    table.insert(data, {
        base_id = baseId,
        level = lv
    })
    return self:summary(data)
end

function SingleMapleTreasureSummary:summary(data)
    return self:_summary(data)
end

return SingleMapleTreasureSummary