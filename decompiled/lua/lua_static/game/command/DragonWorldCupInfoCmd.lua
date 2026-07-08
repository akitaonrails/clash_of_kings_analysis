local DragonWorldCupInfoCmd = class("DragonWorldCupInfoCmd", LuaCommandBase)

function DragonWorldCupInfoCmd.create()
  local ret = DragonWorldCupInfoCmd.new()
  ret:initWithName("worldcup.info")
  return ret
end

function DragonWorldCupInfoCmd:handleReceive( dict )
	MyPrint("DragonWorldCupInfoCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.info" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupInfoCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupInfoCmd params")


	require("game.dragonWorldCup.DragonWorldCupManager").parseWorldCupData(infoTable)
	CCSafeNotificationCenter:postNotification("dragon.worldcup.data.back")

	return true
end

return DragonWorldCupInfoCmd
