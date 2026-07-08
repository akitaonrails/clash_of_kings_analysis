local AllianceWarCommand = class("AllianceWarCommand", LuaCommandBase)

function AllianceWarCommand:create(side)
    local ret = AllianceWarCommand.new()
    ret:initWithName("alliance.team.ls")
    ret:putParam("side", CCInteger:create(atoi(side)))
    return ret
end

function AllianceWarCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    CCSafeNotificationCenter:postNotification("DRAGON_OB_ALLIANCEWAR", params)
    return true
end

return AllianceWarCommand