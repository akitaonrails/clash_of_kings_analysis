local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleMapleGroupSummary = class("SingleMapleGroupSummary", AbstractSummary)

function SingleMapleGroupSummary:ctor()
    self.super.ctor(self, "Single_maple_group")
    self.m_data = {}
end

function SingleMapleGroupSummary:parseData(tbl)
    
end

function SingleMapleGroupSummary:summaryPower(groupLv, curLv)
    local data = {}
    table.insert(data, {
        level_group = groupLv,
        current_level = curLv
    })
    return self:summary(data)
end

function SingleMapleGroupSummary:summary(data)
    return self:_summary(data)
end

return SingleMapleGroupSummary