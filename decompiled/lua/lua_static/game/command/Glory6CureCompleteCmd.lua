local Glory6CureCompleteCmd = class("Glory6CureCompleteCmd", LuaCommandBase)

function Glory6CureCompleteCmd.create(uuid)
	local ret = Glory6CureCompleteCmd.new()
	ret:initWithName("weakness.cureComplete")
	ret:putParam("uuid", CCString:create(uuid))
	return ret
end

function Glory6CureCompleteCmd:handleReceive( dict )
	MyPrint("Glory6CureCompleteCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "weakness.cureComplete" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("Glory6CureCompleteCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "Glory6CureCompleteCmd params")

	require("game.Glory6.Glory6Manager").weakCureComplete(params)

	return true
end

return Glory6CureCompleteCmd
