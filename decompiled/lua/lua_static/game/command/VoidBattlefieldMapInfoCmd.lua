local VoidBattlefieldMapInfoCmd = class("VoidBattlefieldMapInfoCmd", LuaCommandBase)

function VoidBattlefieldMapInfoCmd:create(callBack, failCallBack )
    local ret = VoidBattlefieldMapInfoCmd.new()
    ret:initWithName("vacant.mapinfo")
    
    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function VoidBattlefieldMapInfoCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end 
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function VoidBattlefieldMapInfoCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    if self._failCallBack then
        self._failCallBack()
    end
end

return VoidBattlefieldMapInfoCmd