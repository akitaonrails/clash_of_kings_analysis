local DragonWorldCupMatchInfoCmd = class("DragonWorldCupMatchInfoCmd", LuaCommandBase)

function DragonWorldCupMatchInfoCmd.create(allianceId)
  local ret = DragonWorldCupMatchInfoCmd.new()
  ret:initWithName("worldcup.matchInfo")
  ret:putParam("allianceId", CCString:create(allianceId))
  ret.allianceId = allianceId
  return ret
end

function DragonWorldCupMatchInfoCmd:handleReceive( dict )
	MyPrint("DragonWorldCupMatchInfoCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.matchInfo" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupMatchInfoCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupMatchInfoCmd params")

	require("game.dragonWorldCup.DragonWorldCupManager").parseMatchData(infoTable, self.allianceId)
	
	CCSafeNotificationCenter:postNotification("dragon.worldcup.matchInfo.back")

	return true
end

return DragonWorldCupMatchInfoCmd
