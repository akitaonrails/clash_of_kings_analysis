local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleHeroStarSummary = class("SingleHeroStarSummary", AbstractSummary)

function SingleHeroStarSummary:ctor()
    self.super.ctor(self, "Single_HeroStar")
    self.m_data = {}
end

function SingleHeroStarSummary:parseData(tbl)
    
end

function SingleHeroStarSummary:summaryPower(skillId, skillLv)
    local data = {}
    table.insert(data, {
        id = skillId,
        level = skillLv
    })
    return self:summary(data)
end

function SingleHeroStarSummary:summary(data)
    return self:_summary(data)
end

return SingleHeroStarSummary