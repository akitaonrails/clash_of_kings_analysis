local DragonWorldCupSignUpTimeCmd = class("DragonWorldCupSignUpTimeCmd", LuaCommandBase)

function DragonWorldCupSignUpTimeCmd.create()
  local ret = DragonWorldCupSignUpTimeCmd.new()
  ret:initWithName("worldcup.battleTimeInfo")
  return ret
end

function DragonWorldCupSignUpTimeCmd:handleReceive( dict )
	MyPrint("DragonWorldCupSignUpTimeCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.battleTimeInfo" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupSignUpTimeCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupSignUpTimeCmd params")
	
	require("game.dragonWorldCup.DragonWorldCupManager").parseBattleRoomData(infoTable)

	CCSafeNotificationCenter:postNotification("dragon.worldcup.signup.time")

	return true
end

return DragonWorldCupSignUpTimeCmd
