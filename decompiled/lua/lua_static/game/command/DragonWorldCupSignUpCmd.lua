local DragonWorldCupSignUpCommand = class("DragonWorldCupSignUpCommand", LuaCommandBase)

function DragonWorldCupSignUpCommand.create(zone)
  local ret = DragonWorldCupSignUpCommand.new()
  ret:initWithName("worldcup.apply")
  ret:putParam("zone", CCString:create(zone))
  return ret
end

function DragonWorldCupSignUpCommand:handleReceive( dict )
	MyPrint("DragonWorldCupSignUpCommand:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.apply" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupSignUpCommand:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
		if errorCode == "5200021" then
			local applyPower = params:valueForKey("applyPower"):getCString()
			applyPower = tonumber(applyPower) or 100000000
			CCCommonUtilsForLua:call("flyText", getLang("5200021", CC_CMDITOA(applyPower)))
		elseif errorCode == "9201236" then
			local days = atoi(params:valueForKey("days"):getCString())
			CCCommonUtilsForLua:call("flyText", getLang("9201236", CC_CMDITOA(days)))
		else
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local infoTable = dictToLuaTable(dict)
	dump(infoTable, "DragonWorldCupSignUpCommand params")

	CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201254"))
	require("game.dragonWorldCup.DragonWorldCupManager").applySuccess(infoTable)
	
	CCSafeNotificationCenter:postNotification("msg.worldcup.signup")
	-- CCSafeNotificationCenter:postNotification("dragon.worldcup.signup.back")

	return true
end

return DragonWorldCupSignUpCommand
