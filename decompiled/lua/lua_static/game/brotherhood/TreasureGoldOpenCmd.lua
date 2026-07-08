local TreasureGoldOpenCmd = class("TreasureGoldOpenCmd", LuaCommandBase) 

function TreasureGoldOpenCmd:create(callBack )
    -- body
    local ret = TreasureGoldOpenCmd.new()
    ret:initWithName("mine.openUI")

    ret._callBack = callBack

    self.isError = false

    return ret
end

function TreasureGoldOpenCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

    return true
end

function TreasureGoldOpenCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    -- if self._callBack then
    --     self._callBack(false)
    -- end
end

return TreasureGoldOpenCmd