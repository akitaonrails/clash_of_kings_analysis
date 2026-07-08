--@author: mm
--@date: 2016-12-26

--pre decl
local Dprint = Dprint
local ToolController = ToolController
local GlobalData = GlobalData
local UIComponent = UIComponent
local math = math

--const
local GENERAL_SKILL_RESET = "skill.clear"

--class
local GeneralSkillResetCommand = class("GeneralSkillResetCommand", LuaCommandBase)

--fields
GeneralSkillResetCommand.m_itemId = nil --str

--functions
function GeneralSkillResetCommand:create(uid, abilityId, itemId, page, funcSucc, funcFail) --cmd|string,string,string,int
    local ret = GeneralSkillResetCommand.new()
    ret:initWithName(GENERAL_SKILL_RESET)

    ret.m_itemId = itemId
    ret.m_funcSucc = funcSucc
    ret.m_funcFail = funcFail

    ret:putParam("gUid", CCString:create(uid))
    -- //putParam("abilityId", CCString:create(abilityId))
    if (ret.m_itemId ~= "") then
        ret:putParam("itemUUid", CCString:create(ret.m_itemId))
    end
    ret:putParam("page", CCInteger:create(page+1))
    Dprint("GeneralSkillResetCommand | create")
    return ret
end

function GeneralSkillResetCommand:handleReceive( dict )
    Dprint("GeneralSkillResetCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("GeneralSkillResetCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if (flag["gold"] ~= nil) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        playerInfo:setProperty("gold", tonumber(flag["gold"]))
        UIComponent:call("updateGold", playerInfo:getProperty("gold"))
    end

    if(self.m_itemId ~= "") then
        local tool = ToolController:call("getToolInfoByIdForLua", 200040)
        local tCnt = math.max(tool:call("getCNT") - 1, 0)
        tool:call("setCNT", tCnt)
    end
    Dprint("GeneralSkillResetCommand:handleReceive before funcSucc")
    self.m_funcSucc(flag)
    return true
end

return GeneralSkillResetCommand


