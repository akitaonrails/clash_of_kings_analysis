local Glory6UnlockUpgradeCmd = class("Glory6UnlockUpgradeCmd", LuaCommandBase)

function Glory6UnlockUpgradeCmd.create(uuid, useGold)
  local ret = Glory6UnlockUpgradeCmd.new()
  ret:initWithName("buildingUnlock.glory")
  ret:putParam("uuid", CCString:create(uuid))
  ret:putParam("cost", CCInteger:create(useGold))
  ret.uuid = uuid
  return ret
end

function Glory6UnlockUpgradeCmd:handleReceive( dict )
	MyPrint("Glory6UnlockUpgradeCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "buildingUnlock.glory" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("Glory6UnlockUpgradeCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "Glory6UnlockUpgradeCmd params")
	
	local buildInfo = FunBuildController:call("getFunBuildInfoByUuid", self.uuid)
	buildInfo:call("SetInfoFromServer", dict)

	if (params:objectForKey("remainGold")) then
        local gold = params:valueForKey("remainGold"):doubleValue()
        local gd = GlobalData:call("shared")
        local playerInfo = gd:call("getPlayerInfo")
        playerInfo:setProperty("gold", gold)
        dump("Glory6UnlockUpgradeCmd_fubin  "..tostring(gold))
        CCSafeNotificationCenter:postNotification(MSG_CITY_RESOURCES_UPDATE)
	end

	--todo open upgrade view
	CCSafeNotificationCenter:postNotification("glory.unlock.upgrade", CCString:create(self.uuid))

	return true
end

return Glory6UnlockUpgradeCmd
