local DragonWorldCupKPMatchInfoCmd = class("DragonWorldCupKPMatchInfoCmd", LuaCommandBase)

function DragonWorldCupKPMatchInfoCmd.create()
  local ret = DragonWorldCupKPMatchInfoCmd.new()
  ret:initWithName("worldcup.kpMatchInfo")
  return ret
end

function DragonWorldCupKPMatchInfoCmd:handleReceive( dict )
	MyPrint("DragonWorldCupKPMatchInfoCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.kpMatchInfo" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupKPMatchInfoCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupKPMatchInfoCmd params")
	
	require("game.dragonWorldCup.DragonWorldCupManager").parseKpMatchData(infoTable)

	CCSafeNotificationCenter:postNotification("dragon.worldcup.kpmatch.info")

	return true
end

return DragonWorldCupKPMatchInfoCmd
