--@author: mm
--@date: 2016-12-26

--pre decl
local Dprint = Dprint
local GlobalData = GlobalData
local UIComponent = UIComponent
local math = math
local GeneralManager = GeneralManager

--const
local GENERAL_ABILITY_RESET_COMMAND = "ability.random"
local GENERAL_ABILITY_RESET = "generalAbilityReset"

--class
local GeneralAbilityResetCommand = class("GeneralAbilityResetCommand", LuaCommandBase)

--fields
GeneralAbilityResetCommand.m_uid = nil
GeneralAbilityResetCommand.m_abilityId = nil
GeneralAbilityResetCommand.m_index = 0

--functions
function GeneralAbilityResetCommand:create(uid, abilityId, index, reset, funcSucc, funcFail) --cmd|string,string,int,string
    local ret = GeneralAbilityResetCommand.new()
    ret:initWithName(GENERAL_ABILITY_RESET_COMMAND)

    ret.m_uid = uid
    ret.m_abilityId = abilityId
    ret.m_index = index

    ret.m_funcSucc = funcSucc
    ret.m_funcFail = funcFail

    ret:putParam("gUid", CCString:create(uid))
    if (index ~= -1) then
        ret:putParam("index", CCInteger:create(index))
    end
    if (reset ~= "") then
        ret:putParam("reset", CCString:create(reset))
    end
    Dprint("GeneralAbilityResetCommand | create")
    return ret
end

function GeneralAbilityResetCommand:handleReceive( dict )
    Dprint("GeneralAbilityResetCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("GeneralAbilityResetCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    GeneralManager:call("getInstance"):setProperty("isSendingResetCommand", false)
    local info = GlobalData:getProperty("generals")[self.m_uid]
    if flag["ids"] ~= nil then
        GeneralManager:call("getInstance"):call("resetGeneralAbility", info, flag["ids"])
    end
    if (self.m_index == -1) then
-- //            PopupViewController:getInstance():addPopupView(GeneralChooseAbilityPanel:create(info.abilityToChoose[0], info.abilityToChoose[1], &info, true), false)
    else
        CCSafeNotificationCenter:postNotification(GENERAL_ABILITY_RESET)
    end
    if flag["gold"] ~= nil then
        local playerInfo = GlobalData:getProperty("playerInfo")
        playerInfo:setProperty("gold", flag["gold"])
        UIComponent:call("updateGold", playerInfo:getProperty("gold"))
    end

    return true
end

return GeneralAbilityResetCommand


