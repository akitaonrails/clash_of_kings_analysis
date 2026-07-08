-- 战场信息命令 
local VoidBattlefieldWarCmd = class("VoidBattlefieldWarCmd", LuaCommandBase)

function VoidBattlefieldWarCmd.create(kingdomId, callBack, failCallBack)
	local ret = VoidBattlefieldWarCmd.new()
	ret:initWithName("vacant.war")
	ret:putParam("kingdomid", CCInteger:create(kingdomId))

	ret._callBack = callBack
    ret._failCallBack = failCallBack

	ret.isError = false
	
	return ret
end

function VoidBattlefieldWarCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict)
    if (type(tbl) == "boolean") then
        return tbl
	end

	if self._callBack and not self.isError then
        self._callBack(tbl)
    end
    
	return true
end

function VoidBattlefieldWarCmd:errorCallBack(tbl)
    -- body
    self.isError = true
    if self._failCallBack then
        self._failCallBack(tbl)
    end
end

return VoidBattlefieldWarCmd
