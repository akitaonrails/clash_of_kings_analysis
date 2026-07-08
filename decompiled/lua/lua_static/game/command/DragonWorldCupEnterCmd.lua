local DragonWorldCupEnterCmd = class("DragonWorldCupEnterCmd", LuaCommandBase)

function DragonWorldCupEnterCmd.create(allianceId, isOb)
  local ret = DragonWorldCupEnterCmd.new()
  ret:initWithName("worldcup.enter")
  ret:putParam("allianceId", CCString:create(allianceId))
  ret:putParam("isOb", CCBool:create(isOb))
  return ret
end

function DragonWorldCupEnterCmd:handleReceive( dict )
	MyPrint("DragonWorldCupEnterCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.enter" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupEnterCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			--进入cd错误码
			if errorCode == "140173" then
				local enterCDTime = params:valueForKey("enterCdTime"):doubleValue()
				CCCommonUtilsForLua:call("flyText", getLang(errorCode, format_time(enterCDTime)))
			else
				CCCommonUtilsForLua:call("flyText", getLang(errorCode))
			end

			GameController:call("removeWaitInterface")
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupEnterCmd params")

	require("game.dragonWorldCup.DragonWorldCupManager").enterDragonBattleWorld(infoTable)

	return true
end

return DragonWorldCupEnterCmd
