local KingNotifyCmd = class("KingNotifyCmd", LuaCommandBase)
function KingNotifyCmd.create()
    local ret = KingNotifyCmd.new()
    ret:initWithName("king.notification.online")
    return ret
end

function KingNotifyCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    return true
end

return KingNotifyCmd