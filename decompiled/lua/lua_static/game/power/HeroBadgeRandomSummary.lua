local AbstractSummary = Drequire("game.power.AbstractSummary")

local HeroBadgeRandomSummary = class("HeroBadgeRandomSummary", AbstractSummary)

function HeroBadgeRandomSummary:ctor()
    self.super.ctor(self, "WithHero_BadgeRandom")
    self.m_data = {}
end

function HeroBadgeRandomSummary:parseData(tbl)
    
end

function HeroBadgeRandomSummary:summaryPower(lv, val)
    local data = {}
    table.insert(data, {
        level = lv,
        value = val
    })
    return self:summary(data)
end

function HeroBadgeRandomSummary:summary(data)
    return self:_summary(data)
end

return HeroBadgeRandomSummary