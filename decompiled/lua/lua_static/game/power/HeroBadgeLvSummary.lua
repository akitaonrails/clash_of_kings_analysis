local AbstractSummary = Drequire("game.power.AbstractSummary")

local HeroBadgeLvSummary = class("HeroBadgeLvSummary", AbstractSummary)

function HeroBadgeLvSummary:ctor()
    self.super.ctor(self, "WithHero_BadgeLv")
    self.m_data = {}
end

function HeroBadgeLvSummary:parseData(tbl)
    
end

function HeroBadgeLvSummary:summaryPower(co, st, lv)
    local data = {}
    table.insert(data, {
        color = co,
        star = st,
        level = lv
    })
    return self:summary(data)
end

function HeroBadgeLvSummary:summary(data)
    return self:_summary(data)
end

return HeroBadgeLvSummary