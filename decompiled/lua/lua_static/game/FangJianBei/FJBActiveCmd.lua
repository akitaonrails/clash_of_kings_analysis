--@author: mm
--@date: 2016-11-14

-- 激活奇迹buff
local FJBActiveCmd = class("FJBActiveCmd", LuaCommandBase)
function FJBActiveCmd:create( nLevel, callBack )
	-- body
    -- MyPrint("FJBActiveCmd new")

    local ret = FJBActiveCmd.new()
    ret:initWithName("miracleBuff.active")

    -- dump(nLevel, "@@ FJBActiveCmd")

	
	ret:putParam("level", CCInteger:create( tonumber(nLevel) ))
	ret._callBack = callBack

	-- MyPrint("FJBActiveCmd new")
    self.isError = false

    return ret
end

function FJBActiveCmd:handleReceive( dict )
	-- dump(dict, "@@ FJBActiveCmd")

	-- Dprint("GeneralAbilityChooseCommand: handleReceive")
    local tbl, params = self:parseMsg(dict,true)

    if self._callBack and not self.isError then
        -- self._callBack(true)
        CCSafeNotificationCenter:call("postNotification", "miracleBuff.active.result", CCBool:create(true))
    end

	return true
end

function FJBActiveCmd:errorCallBack( tbl )
    -- body
    -- dump(tbl, "@@ FJBActiveCmd:errorCallBack")
    self.isError = true
    if self._callBack then
        -- self._callBack(false)
        CCSafeNotificationCenter:call("postNotification", "miracleBuff.active.result", CCBool:create(false))
    end
end

return FJBActiveCmd
