local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleSkyCityScienceSummary = class("SingleSkyCityScienceSummary", AbstractSummary)

function SingleSkyCityScienceSummary:ctor()
    self.super.ctor(self, "All_Sky_City_science")
    self.m_data = {}
end

function SingleSkyCityScienceSummary:parseData(tbl)
    
end

function SingleSkyCityScienceSummary:summary(data)
    return self:_summary(data)
end

function SingleSkyCityScienceSummary:summaryPower(id, lv)
    local data = {}
    table.insert(data, {
        level = lv,
        scienceId = id
    })
    return self:summary(data)
end

return SingleSkyCityScienceSummary