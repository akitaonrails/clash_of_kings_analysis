local InvitesAllianceCommand = class("InvitesAllianceCommand", LuaCommandBase)

function InvitesAllianceCommand:create(uid)
    local ret = InvitesAllianceCommand.new()
    ret:initWithName("al.invite")
    ret:putParam("playerId", CCString:create(uid))
    return ret
end

function InvitesAllianceCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("115259"))
    return true
end

return InvitesAllianceCommand