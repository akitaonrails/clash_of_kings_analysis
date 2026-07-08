local DragonWorldCupChampionDetailCmd = class("DragonWorldCupChampionDetailCmd", LuaCommandBase)

function DragonWorldCupChampionDetailCmd.create(allianceId)
  local ret = DragonWorldCupChampionDetailCmd.new()
  ret:initWithName("worldcup.championDetail")
  ret:putParam("allianceId", CCString:create(allianceId))
  ret.allianceId = allianceId
  return ret
end

function DragonWorldCupChampionDetailCmd:handleReceive( dict )
	MyPrint("DragonWorldCupChampionDetailCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.championDetail" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupChampionDetailCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupChampionDetailCmd params")

	require("game.dragonWorldCup.DragonWorldCupManager").parseChampionDetailData(infoTable)
	
	CCSafeNotificationCenter:postNotification("dragon.worldcup.championDetail.back")
	
	return true
end

return DragonWorldCupChampionDetailCmd
