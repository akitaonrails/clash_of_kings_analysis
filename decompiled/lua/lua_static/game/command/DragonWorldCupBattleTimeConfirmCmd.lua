local DragonWorldCupBattleTimeConfirmCmd = class("DragonWorldCupBattleTimeConfirmCmd", LuaCommandBase)

function DragonWorldCupBattleTimeConfirmCmd.create(index, timeIndex)
	local ret = DragonWorldCupBattleTimeConfirmCmd.new()
	ret:initWithName("worldcup.battleTimeConfirm")
	ret:putParam("index", CCInteger:create(index))
	--冠军赛决赛赛才有此字断
	if timeIndex then
		ret:putParam("timeIndex", CCInteger:create(timeIndex))
	end
	ret.index = index
	ret.timeIndex = timeIndex
	return ret
end

function DragonWorldCupBattleTimeConfirmCmd:handleReceive( dict )
	MyPrint("DragonWorldCupBattleTimeConfirmCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.battleTimeConfirm" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupBattleTimeConfirmCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupBattleTimeConfirmCmd params")
	
	require("game.dragonWorldCup.DragonWorldCupManager").chooseTimeSuccess(infoTable)

	CCSafeNotificationCenter:postNotification("dragon.worldcup.signup.time.done")

	return true
end

return DragonWorldCupBattleTimeConfirmCmd
