local TreasureGoldHelpCmd = class("TreasureGoldHelpCmd", LuaCommandBase)

function TreasureGoldHelpCmd:create(callBack )
	-- body
    Dprint("TreasureGoldHelpCmd.create")
    local ret = TreasureGoldHelpCmd.new()
    ret:initWithName("mine.goldhelp")

	ret._callBack = callBack

    self.isError = false

    return ret
end

function TreasureGoldHelpCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if self._callBack and not self.isError then
        self._callBack(tbl)
    end

	return true
end

function TreasureGoldHelpCmd:errorCallBack( tbl )
    -- body
    self.isError = true
    if self._callBack then
        self._callBack(false)
    end
    LuaController:flyHint("", "", getLang(tbl.errorCode))
end

return TreasureGoldHelpCmd