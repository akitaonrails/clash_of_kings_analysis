local DragonWorldCupGetRankListCmd = class("DragonWorldCupGetRankListCmd", LuaCommandBase)

function DragonWorldCupGetRankListCmd.create()
  local ret = DragonWorldCupGetRankListCmd.new()
  ret:initWithName("worldcup.rank")
  return ret
end

function DragonWorldCupGetRankListCmd:handleReceive( dict )
	MyPrint("DragonWorldCupGetRankListCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.rank" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupGetRankListCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupGetRankListCmd params")
		
	require("game.dragonWorldCup.DragonWorldCupManager").parseRankData(infoTable)

	CCSafeNotificationCenter:postNotification("dragon.worldcup.rank.info")

	return true
end

return DragonWorldCupGetRankListCmd
