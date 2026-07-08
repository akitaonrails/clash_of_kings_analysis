-- 虚空墓地死兵召回cmd
local VoidBattlefieldTombreviveCmd = class("VoidBattlefieldTombreviveCmd", LuaCommandBase)

function VoidBattlefieldTombreviveCmd:create(callBack, failCallBack )
    local ret = VoidBattlefieldTombreviveCmd.new()
    ret:initWithName("vacant.revive")
    
    ret._callBack = callBack
    ret._failCallBack = failCallBack

    self.isError = false

    return ret
end

function VoidBattlefieldTombreviveCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end 
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function VoidBattlefieldTombreviveCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    if self._failCallBack then
        self._failCallBack()
    end
end

return VoidBattlefieldTombreviveCmd