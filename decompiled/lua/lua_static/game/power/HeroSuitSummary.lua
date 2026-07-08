local AbstractSummary = Drequire("game.power.AbstractSummary")

local HeroSuitSummary = class("HeroSuitSummary", AbstractSummary)

function HeroSuitSummary:ctor()
    self.super.ctor(self, "WithHero_Suit")
    self.m_data = {}
end

function HeroSuitSummary:parseData(tbl)
    
end

function HeroSuitSummary:summaryPower(suitId)
    local data = {}
    table.insert(data, {
        id = suitId
    })
    return self:summary(data)
end

function HeroSuitSummary:summary(data)
    return self:_summary(data)
end

return HeroSuitSummary