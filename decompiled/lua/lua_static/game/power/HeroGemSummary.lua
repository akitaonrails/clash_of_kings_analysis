local AbstractSummary = Drequire("game.power.AbstractSummary")

local HeroGemSummary = class("HeroGemSummary", AbstractSummary)

function HeroGemSummary:ctor()
    self.super.ctor(self, "WithHero_Gem")
    self.m_data = {}
end

function HeroGemSummary:parseData(tbl)
    
end

function HeroGemSummary:summaryPower(gType, gSubType, gColor, gLevel)
    local data = {}
    table.insert(data, {
        type = gType,
        subtype = gSubType,
        color = gColor,
        level = gLevel
    })
    return self:summary(data)
end

function HeroGemSummary:summary(data)
    return self:_summary(data)
end

return HeroGemSummary