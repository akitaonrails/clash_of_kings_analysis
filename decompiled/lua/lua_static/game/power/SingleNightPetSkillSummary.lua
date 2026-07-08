local AbstractSummary = Drequire("game.power.AbstractSummary")

local SingleNightPetSkillSummary = class("SingleNightPetSkillSummary", AbstractSummary)

function SingleNightPetSkillSummary:ctor()
    self.super.ctor(self, "Single_NightPetSkill")
    self.m_data = {}
end

function SingleNightPetSkillSummary:parseData(tbl)
    
end

function SingleNightPetSkillSummary:summary(data)
    return self:_summary(data)
end

function SingleNightPetSkillSummary:summaryPower(groupId, skillLv)
    local data = {}
    table.insert(data, {
        skill_group_id = groupId,
        level = skillLv
    })
    return self:summary(data)
end

return SingleNightPetSkillSummary