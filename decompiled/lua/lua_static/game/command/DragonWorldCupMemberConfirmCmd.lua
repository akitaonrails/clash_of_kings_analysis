local DragonWorldCupMemberConfirmCommand = class("DragonWorldCupMemberConfirmCommand", LuaCommandBase)

function DragonWorldCupMemberConfirmCommand.create(selected, firstOn)
  local ret = DragonWorldCupMemberConfirmCommand.new()
  ret:initWithName("worldcup.memberconfirm")
  ret:putParam("selected",CCString:create(selected))
  ret:putParam("firstOn", CCString:create(firstOn))
  return ret
end

function DragonWorldCupMemberConfirmCommand:handleReceive( dict )
	MyPrint("DragonWorldCupMemberConfirmCommand:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.memberconfirm" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupMemberConfirmCommand:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupMemberConfirmCommand params")
	
	CCSafeNotificationCenter:postNotification("dragon.worldcup.memberlist.confirm.back")
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("5200044"))

	return true
end

return DragonWorldCupMemberConfirmCommand
