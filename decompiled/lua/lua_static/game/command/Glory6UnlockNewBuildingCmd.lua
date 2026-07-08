local Glory6UnlockNewBuildingCmd = class("Glory6UnlockNewBuildingCmd", LuaCommandBase)

function Glory6UnlockNewBuildingCmd.create(itemId, positionId)
  local ret = Glory6UnlockNewBuildingCmd.new()
  ret:initWithName("buildingUnlock.newbuilding")
  ret:putParam("itemId", CCString:create(tostring(itemId)))
  ret:putParam("positionId", CCString:create(tostring(positionId)))
  return ret
end

function Glory6UnlockNewBuildingCmd:handleReceive( dict )
	MyPrint("Glory6UnlockNewBuildingCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "buildingUnlock.newbuilding" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("Glory6UnlockNewBuildingCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "Glory6UnlockNewBuildingCmd params")

	CCSafeNotificationCenter:postNotification("glory.unlock.upgrade", CCString:create(self.m_itemId))
	
	return true
end

return Glory6UnlockNewBuildingCmd