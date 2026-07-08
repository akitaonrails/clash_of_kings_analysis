local Glory6UnlockInfoCmd = class("Glory6UnlockInfoCmd", LuaCommandBase)

function Glory6UnlockInfoCmd.create(uuid, unlockType)
  local ret = Glory6UnlockInfoCmd.new()
  ret:initWithName("buildingUnlock.info")
  ret:putParam("type", CCInteger:create(tonumber(unlockType)))
  ret.uuid = uuid
  return ret
end

function Glory6UnlockInfoCmd:handleReceive( dict )
	MyPrint("Glory6UnlockInfoCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "buildingUnlock.info" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("Glory6UnlockInfoCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "Glory6UnlockInfoCmd params")
	
	--todo open upgrade view

	local pobj = CCDictionary:create()
	local count = dict:valueForKey("count"):doubleValue()
	pobj:setObject(CCString:create(tostring(count)), "count")
	pobj:setObject(CCString:create(self.uuid), "uuid")

	CCSafeNotificationCenter:postNotification("glory.show.unlock.info", pobj)

	return true
end

return Glory6UnlockInfoCmd
