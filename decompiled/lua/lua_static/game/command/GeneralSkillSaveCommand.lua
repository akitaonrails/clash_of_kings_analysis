--@author: mm
--@date: 2016-12-26

--pre decl
local Dprint = Dprint
local GeneralManager = GeneralManager

--const
local GENERAL_SKILL_SAVE_COMMAND = "skill.save"
local SAVE_SKILL_FAIL = "saveSkillFAIL"
local SAVE_SKILL_SUCCESS = "saveSkillSuccess"

--class
local GeneralSkillSaveCommand = class("GeneralSkillSaveCommand", LuaCommandBase)

--fields
GeneralSkillSaveCommand.m_flag = false --bool
GeneralSkillSaveCommand.m_abilityId = nil --str
GeneralSkillSaveCommand.m_skillId = nil --str
GeneralSkillSaveCommand.m_mapIdx = 0 --int

--functions
function GeneralSkillSaveCommand:create(uid, abilityId, dic, flag, skillId, mapIdx, callback) --cmd|string,string,ccdict*,bool,string,int
    local ret = GeneralSkillSaveCommand.new()
    ret:initWithName(GENERAL_SKILL_SAVE_COMMAND)

    Dprint("GeneralSkillSaveCommand uid/abitltyid/flag/skillid/mapidx", uid, abilityId, flag, skillId, mapIdx)

    ret.m_abilityId = abilityId
    ret.m_flag = flag
    ret.m_skillId = skillId
    ret.m_mapIdx = mapIdx

    ret:putParam("gUid", CCString:create(uid))
    ret:putParam("abilityId", CCString:create(abilityId))
    ret:putParam("skill", dic)
    ret:putParam("page", CCInteger:create(mapIdx + 1))

    Dprint("GeneralSkillSaveCommand | create")
    return ret
end

function GeneralSkillSaveCommand:handleReceive( dict )
    Dprint("GeneralSkillSaveCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("GeneralSkillSaveCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        if (self.m_flag) then --//单一的一次点存
            GeneralManager:call("getInstance"):call("saveSkillFail", self.m_abilityId, self.m_skillId, self.m_mapIdx)
            CCSafeNotificationCenter:postNotification(SAVE_SKILL_FAIL, CCString:create(self.m_skillId))
        end
        return flag
    end

    CCSafeNotificationCenter:postNotification(SAVE_SKILL_SUCCESS, CCString:create(self.m_skillId))
    return true
end

return GeneralSkillSaveCommand


