--@author: mm
--@date: 2016-11-14

-- 激活奇迹buff
local FJBActiveCancelCmd = class("FJBActiveCancelCmd", LuaCommandBase)
function FJBActiveCancelCmd:create(callBack )
	-- body
    -- MyPrint("FJBActiveCancelCmd new")

    local ret = FJBActiveCancelCmd.new()
    ret:initWithName("miracleBuff.cancel")

    -- dump(nLevel, "@@ FJBActiveCancelCmd")

	ret._callBack = callBack

	-- MyPrint("FJBActiveCancelCmd new")
    self.isError = false

    return ret
end

function FJBActiveCancelCmd:handleReceive( dict )
	-- dump(dict, "@@ FJBActiveCancelCmd")

	-- Dprint("GeneralAbilityChooseCommand: handleReceive")
    local tbl, params = self:parseMsg(dict,true)

    if self._callBack and not self.isError then
        -- self._callBack(true)
        CCSafeNotificationCenter:call("postNotification", "miracleBuff.cancel.result", CCBool:create(true))
    end

	return true
end

function FJBActiveCancelCmd:errorCallBack( tbl )
    -- body
    -- dump(tbl, "@@ FJBActiveCancelCmd:errorCallBack")
    self.isError = true
    if self._callBack then
        -- self._callBack(false)
        CCSafeNotificationCenter:call("postNotification", "miracleBuff.cancel.result", CCBool:create(false))
    end
end

return FJBActiveCancelCmd