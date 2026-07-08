local DragonWorldCupSupportCmd = class("DragonWorldCupSupportCmd", LuaCommandBase)

function DragonWorldCupSupportCmd.create(allianceId)
  local ret = DragonWorldCupSupportCmd.new()
  ret:initWithName("worldcup.support")
  ret:putParam("allianceId",CCString:create(allianceId))
  ret.allianceId = allianceId
  return ret
end

function DragonWorldCupSupportCmd:handleReceive( dict )
	MyPrint("DragonWorldCupSupportCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.support" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupSupportCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	CCSafeNotificationCenter:postNotification("dragon.worldcup.support.success", CCString:create(self.allianceId))
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("5200126"))

	return true
end

return DragonWorldCupSupportCmd
