local AbstractSummary = Drequire("game.power.AbstractSummary")

local ScienceSummary = class("ScienceSummary", AbstractSummary)

function ScienceSummary:ctor()
    self.super.ctor(self, "All_Science")
    self.m_data = {}
end

function ScienceSummary:parseData(tbl)
    
end

function ScienceSummary:summary(data)
    return self:_summary(data)
end

return ScienceSummary