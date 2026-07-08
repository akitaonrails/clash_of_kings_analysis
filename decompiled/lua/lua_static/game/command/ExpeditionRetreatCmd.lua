local ExpeditionRetreatCmd = class("ExpeditionRetreatCmd", LuaCommandBase)

function ExpeditionRetreatCmd:create(index)
    local ret = ExpeditionRetreatCmd.new()
    ret:initWithName("expedition.supermine.retreat")
    ret:putParam("index", CCInteger:create(atoi(index)))
    return ret
end

function ExpeditionRetreatCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- CCSafeNotificationCenter:postNotification("DRAGON_OB_ALLIANCEWAR", params)
    return true
end

return ExpeditionRetreatCmd