local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleHeroLevelSummary = class("SingleHeroLevelSummary", AbstractSummary)

function SingleHeroLevelSummary:ctor()
    self.super.ctor(self, "Single_HeroLv")
    self.m_data = {}
end

function SingleHeroLevelSummary:parseData(tbl)
    
end

function SingleHeroLevelSummary:summaryPower(lv)
    local data = {}
    table.insert(data, {
        level = lv
    })
    return self:summary(data)
end

function SingleHeroLevelSummary:summary(data)
    return self:_summary(data)
end

return SingleHeroLevelSummary