local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleImperialCrownSummary = class("SingleImperialCrownSummary", AbstractSummary)

function SingleImperialCrownSummary:ctor()
    self.super.ctor(self, "Single_ImperialCrown")
    self.m_data = {}
end

function SingleImperialCrownSummary:parseData(tbl)
    
end

function SingleImperialCrownSummary:summaryPower(crownId, lv, class, sub)
    local data = {}
    table.insert(data, {
        crown_id = crownId,
        level = lv,
        step = class,
        subClass = sub
    })
    return self:summary(data)
end

function SingleImperialCrownSummary:summary(data)
    return self:_summary(data)
end

return SingleImperialCrownSummary