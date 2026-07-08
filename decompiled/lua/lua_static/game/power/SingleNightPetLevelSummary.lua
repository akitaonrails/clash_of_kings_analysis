local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleNightPetLevelSummary = class("SingleNightPetLevelSummary", AbstractSummary)

function SingleNightPetLevelSummary:ctor()
    self.super.ctor(self, "Single_NightPetLv")
    self.m_data = {}
end

function SingleNightPetLevelSummary:parseData(tbl)
    
end

function SingleNightPetLevelSummary:summary(data)
    return self:_summary(data)
end

function SingleNightPetLevelSummary:summaryPower(baseId, lv)
    local data = {}
    table.insert(data, {
        level = lv,
        color = baseId
    })
    return self:summary(data)
end

return SingleNightPetLevelSummary