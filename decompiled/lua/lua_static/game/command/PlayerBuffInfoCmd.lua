-- 玩家状态协议
local PlayerBuffInfoCmd = class("PlayerBuffInfoCmd", LuaCommandBase)

function PlayerBuffInfoCmd.create(callBack)
    local ret = PlayerBuffInfoCmd.new()
    ret:initWithName("skillcontent.info")
    ret._callBack = callBack
    ret.isError = false
    return ret
end

function PlayerBuffInfoCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    CCSafeNotificationCenter:postNotification("MsgPlayerBuffInfoCmd", params)
    return true
end

return PlayerBuffInfoCmd