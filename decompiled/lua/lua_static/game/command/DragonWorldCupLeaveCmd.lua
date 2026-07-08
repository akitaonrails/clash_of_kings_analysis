local DragonWorldCupLeaveCmd = class("DragonWorldCupLeaveCmd", LuaCommandBase)

function DragonWorldCupLeaveCmd.create()
  local ret = DragonWorldCupLeaveCmd.new()
  ret:initWithName("dragon.battle.leave")
  return ret
end

function DragonWorldCupLeaveCmd:handleReceive( dict )
	MyPrint("DragonWorldCupLeaveCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "dragon.battle.leave" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupLeaveCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		GameController:call("removeWaitInterface")
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupLeaveCmd params")

	require("game.dragonWorldCup.DragonWorldCupManager").leaveDragonBattle(infoTable)

	return true
end

return DragonWorldCupLeaveCmd
