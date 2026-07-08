-- 虚空墓地死兵信息cmd
local VoidBattlefieldTombInfoCmd = class("VoidBattlefieldTombInfoCmd", LuaCommandBase)

function VoidBattlefieldTombInfoCmd:create(callBack, failCallBack )
    local ret = VoidBattlefieldTombInfoCmd.new()
    ret:initWithName("vacant.reviveinfo")
    
    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function VoidBattlefieldTombInfoCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end 
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function VoidBattlefieldTombInfoCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    if self._failCallBack then
        self._failCallBack()
    end
end

return VoidBattlefieldTombInfoCmd