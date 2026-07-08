local AbstractSummary = Drequire("game.power.AbstractSummary")

local DragonSkillSummary = class("DragonSkillSummary", AbstractSummary)

function DragonSkillSummary:ctor()
    self.super.ctor(self, "Single_DragonSkill")
    self.m_data = {}
end

function DragonSkillSummary:parseData(tbl)
    
end

function DragonSkillSummary:getData(skillId, starLv, skillLv)
    local ctl = require("game.ForeignCiviTech.ForeignCiviTechController"):getInstance()

    local summary_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", self.m_summaryId, "formulaIds")
    if not summary_data or summary_data == "" then
        return {}
    end
    local summary_data_ids = string.split(summary_data, ";") 

    local levelValue = "0"
    local levelCfg = luaXmlController:getGroupByKey('luaxml_power_common_dragon_skill_level')
    local levelKey = "dragon_skill_level;"..skillId
    if not table.isNilOrEmpty(levelCfg) then
        local cfgOne = levelCfg[levelKey]
        if cfgOne ~= nil then
            levelValue = cfgOne.value
        end
    end

    local starLevelValue = "0"
    local starLevelCfg = luaXmlController:getGroupByKey('luaxml_power_common_dragon_skill_strenlevel')
    local starLevelKey = "dragon_skill_strenlevel;"..skillId
    if not table.isNilOrEmpty(starLevelCfg) then
        local cfgOne = starLevelCfg[starLevelKey]
        if cfgOne ~= nil then
            starLevelValue = cfgOne.value
        end
    end

    local array = {}
    if skillId ~= ""then
        local temp = {
            id = skillId,
        }
        temp[summary_data_ids[1]] = {
            level = skillLv,
            value = levelValue
        }
        temp[summary_data_ids[2]] = {
            level = starLv,
            value = starLevelValue
        }
        table.insert(array, temp)
    end
    return array
end

function DragonSkillSummary:summary(data)
    return self:_summary(data)
end

function DragonSkillSummary:summaryDragonSkill(skillId, starLv, skillLv)
    local data = self:getData(skillId, starLv, skillLv)
    return self:summary(data)
end

return DragonSkillSummary