local DragonWorldCupGetSupportRewardCmd = class("DragonWorldCupGetSupportRewardCmd", LuaCommandBase)

function DragonWorldCupGetSupportRewardCmd.create()
  local ret = DragonWorldCupGetSupportRewardCmd.new()
  ret:initWithName("worldcup.getSupportReward")
  return ret
end

function DragonWorldCupGetSupportRewardCmd:handleReceive( dict )
	MyPrint("DragonWorldCupGetSupportRewardCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.getSupportReward" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupGetSupportRewardCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	CCSafeNotificationCenter:postNotification("dragon.worldcup.support.reward", params)

	return true
end

return DragonWorldCupGetSupportRewardCmd
