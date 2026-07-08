--@author: mm
--@date: 2016-12-26

--pre decl
local Dprint = Dprint

--const
local GENERAL_SKILL_SWITCH_COMMAND = "skill.switch"

--class
local GeneralSkillSwitchCommand = class("GeneralSkillSwitchCommand", LuaCommandBase)

--fields

--functions
function GeneralSkillSwitchCommand:create(uid, mapIdx, funcSucc, funcFail) --cmd|string,int
    local ret = GeneralSkillSwitchCommand.new()
    ret:initWithName(GENERAL_SKILL_SWITCH_COMMAND)

    ret.m_funcSucc = funcSucc
    ret.m_funcFail = funcFail

    ret:putParam("gUid", CCString:create(uid))
    ret:putParam("page", CCInteger:create(mapIdx + 1))
    Dprint("GeneralSkillSwitchCommand | create")
    return ret
end

function GeneralSkillSwitchCommand:handleReceive( dict )
    Dprint("GeneralSkillSwitchCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("GeneralSkillSwitchCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        if (self.m_funcFail) then
            self.m_funcFail(nil)
        end
        return flag
    end

    if self.m_funcSucc then
        self.m_funcSucc(flag)
    end

    CCSafeNotificationCenter:call("postNotification", "GeneralSkillSwitch_back", params)
    return true
end

return GeneralSkillSwitchCommand


