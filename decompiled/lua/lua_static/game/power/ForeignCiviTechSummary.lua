local AbstractSummary = Drequire("game.power.AbstractSummary")

local ForeignCiviTechSummary = class("ForeignCiviTechSummary", AbstractSummary)

function ForeignCiviTechSummary:ctor()
    self.super.ctor(self, "All_ForeignCivi")
    self.m_data = {}
end

function ForeignCiviTechSummary:parseData(tbl)
    
end

function ForeignCiviTechSummary:getDatByScienceIdAndLv(scienceId, scienceLv)
    local ctl = require("game.ForeignCiviTech.ForeignCiviTechController"):getInstance()
    local array = {}
    if scienceId ~= "" and scienceLv ~= "" then
        table.insert(array, {
            science_id = scienceId,
            science_lv = scienceLv
        })
    end
    return array
end

function ForeignCiviTechSummary:summary(data)
    return self:_summary(data)
end

function ForeignCiviTechSummary:summaryScience(scienceId, scienceLv)
    local data = self:getDatByScienceIdAndLv(scienceId, scienceLv)
    return self:summary(data)
end

return ForeignCiviTechSummary