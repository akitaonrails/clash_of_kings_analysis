--@author: mm
--@date: 2016-12-26

--pre decl
local Dprint = Dprint

--const
local GENERAL_ABILITY_CHOOSE_COMMAND = "ability.confirm"

--class
local GeneralAbilityChooseCommand = class("GeneralAbilityChooseCommand", LuaCommandBase)

--fields

--functions
function GeneralAbilityChooseCommand:create(uid, index, abilityId, funcSucc, funcFail) --cmd|string,int,string
    local ret = GeneralAbilityChooseCommand.new()
    ret:initWithName(GENERAL_ABILITY_CHOOSE_COMMAND)

    ret.m_funcSucc = funcSucc
    ret.m_funcFail = funcFail

    ret:putParam("gUid", CCString:create(uid))
    ret:putParam("aIndex", CCInteger:create(index)) --//0, 1
    Dprint("GeneralAbilityChooseCommand | create")
    return ret
end

function GeneralAbilityChooseCommand:handleReceive( dict )
    Dprint("GeneralAbilityChooseCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("GeneralAbilityChooseCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        if (self.m_funcFail) then
            self.m_funcFail(nil)
        end
        return flag
    end

    self.m_funcSucc(flag)
    return true
end

return GeneralAbilityChooseCommand


