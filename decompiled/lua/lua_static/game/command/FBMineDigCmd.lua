FBMineDigCmd = class("FBMineDigCmd", LuaCommandBase)

function FBMineDigCmd.create(successCallback, failCallback)
  local ret = FBMineDigCmd.new()
  ret:initWithName("mine.dig")
  ret.successCallback = successCallback
  ret.failCallback = failCallback
  return ret
end

function FBMineDigCmd:handleReceive( dict )
	MyPrint("FBMineDigCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "mine.dig" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FBMineDigCmd:handleReceive ... errorCode .. " .. errorCode)
		if (errorCode ~= "") then
			if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
				CCCommonUtilsForLua:call("flyText", getLang(errorCode))
			end
			self.failCallback()
			return true
		end
	end
	
	local gold = params:valueForKey("gold"):intValue()
	GlobalData:call("shared"):getProperty("playerInfo"):setProperty("gold", gold)
	SocialController:call("getInstance"):call("parseCollect", params)
	CCSafeNotificationCenter:postNotification("city_resources_update")
	self.successCallback(params)
	
	return true
end