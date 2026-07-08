local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleArkhamSummary = class("SingleArkhamSummary", AbstractSummary)

function SingleArkhamSummary:ctor()
    self.super.ctor(self, "All_Arkham")
    self.m_data = {}
end

function SingleArkhamSummary:parseData(tbl)
    
end

function SingleArkhamSummary:summaryPower(gp, lv)
    local data = {}
    table.insert(data, {
        group = gp,
        area_level = lv
    })
    return self:summary(data)
end

function SingleArkhamSummary:summary(data)
    return self:_summary(data)
end

return SingleArkhamSummary