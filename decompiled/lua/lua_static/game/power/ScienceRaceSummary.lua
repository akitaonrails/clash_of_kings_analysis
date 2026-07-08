local AbstractSummary = Drequire("game.power.AbstractSummary")

local ScienceRaceSummary = class("ScienceRaceSummary", AbstractSummary)

function ScienceRaceSummary:ctor()
    self.super.ctor(self, "All_ScienceRace")
    self.m_data = {}
end

function ScienceRaceSummary:parseData(tbl)
    
end

function ScienceRaceSummary:summary(data)
    return self:_summary(data)
end

return ScienceRaceSummary