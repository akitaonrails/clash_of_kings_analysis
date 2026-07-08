local AbstractSummary = Drequire("game.power.AbstractSummary")

local BuildingSummary = class("BuildingSummary", AbstractSummary)

function BuildingSummary:ctor()
    self.super.ctor(self, "All_Building")
    self.m_data = {}
end

function BuildingSummary:parseData(tbl)
    
end

function BuildingSummary:summaryPower(baseId, lv)
    local data = {}
    table.insert(data, {
        base_id = baseId,
        level = lv
    })
    return self:summary(data)
end

function BuildingSummary:summary(data)
    return self:_summary(data)
end

return BuildingSummary