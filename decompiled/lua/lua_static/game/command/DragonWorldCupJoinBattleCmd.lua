local DragonWorldCupJoinBattleCmd = class("DragonWorldCupJoinBattleCmd", LuaCommandBase)

function DragonWorldCupJoinBattleCmd.create(uid, join)
  local ret = DragonWorldCupJoinBattleCmd.new()
  ret:initWithName("worldcup.joinBattle")
  ret:putParam("uid", CCString:create(uid))
  ret:putParam("join", CCBool:create(join))
  ret.uid = uid
  return ret
end

function DragonWorldCupJoinBattleCmd:handleReceive( dict )
	MyPrint("DragonWorldCupJoinBattleCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.joinBattle" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupJoinBattleCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupJoinBattleCmd params")

	CCSafeNotificationCenter:postNotification("dragon.worldcup.join.battle", CCString:create(self.uid))

	return true
end

return DragonWorldCupJoinBattleCmd
