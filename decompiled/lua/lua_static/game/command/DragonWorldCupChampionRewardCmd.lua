local DragonWorldCupChampionRewardCmd = class("DragonWorldCupChampionRewardCmd", LuaCommandBase)

function DragonWorldCupChampionRewardCmd.create()
  local ret = DragonWorldCupChampionRewardCmd.new()
  ret:initWithName("worldcup.turnsReward")
  return ret
end

function DragonWorldCupChampionRewardCmd:handleReceive( dict )
	MyPrint("DragonWorldCupChampionRewardCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.turnsReward" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupChampionRewardCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupChampionRewardCmd params")
		
	require("game.dragonWorldCup.DragonWorldCupManager").parseChampionRewardData(infoTable)

	CCSafeNotificationCenter:postNotification("dragon.worldcup.champion.reward")

	return true
end

return DragonWorldCupChampionRewardCmd
