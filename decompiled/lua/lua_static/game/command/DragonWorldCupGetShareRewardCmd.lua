local DragonWorldCupGetShareRewardCmd = class("DragonWorldCupGetShareRewardCmd", LuaCommandBase)

function DragonWorldCupGetShareRewardCmd.create()
  local ret = DragonWorldCupGetShareRewardCmd.new()
  ret:initWithName("worldcup.getShareReward")
  return ret
end

function DragonWorldCupGetShareRewardCmd:handleReceive( dict )
	MyPrint("DragonWorldCupGetShareRewardCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.getShareReward" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupGetShareRewardCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	CCSafeNotificationCenter:postNotification("dragon.worldcup.share.reward", params)

	return true
end

return DragonWorldCupGetShareRewardCmd
