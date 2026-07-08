local DragonWorldCupGetMemberListCommand = class("DragonWorldCupGetMemberListCommand", LuaCommandBase)

function DragonWorldCupGetMemberListCommand.create()
  local ret = DragonWorldCupGetMemberListCommand.new()
  ret:initWithName("worldcup.memberlist")
  return ret
end

function DragonWorldCupGetMemberListCommand:handleReceive( dict )
	MyPrint("DragonWorldCupGetMemberListCommand:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.memberlist" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupGetMemberListCommand:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupGetMemberListCommand params")


	require("game.dragonWorldCup.DragonWorldCupManager").parseManagerData(infoTable)
	CCSafeNotificationCenter:postNotification("dragon.worldcup.memberlist.data.back")

	return true
end

return DragonWorldCupGetMemberListCommand
