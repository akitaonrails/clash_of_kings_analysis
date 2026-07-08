local USER_CHECK_NICK_NAME = "user.check.nickName"

local CheckNickNameCmd = class("CheckNickNameCmd", LuaCommandBase)

function CheckNickNameCmd.create(nickName, callback)
  local ret = CheckNickNameCmd.new()
  ret:initWithName(USER_CHECK_NICK_NAME)
  ret:putParam("nickName",CCString:create(nickName))
  ret.callback = callback
  return ret
end

function CheckNickNameCmd:handleReceive( dict )
	MyPrint("CheckNickNameCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= USER_CHECK_NICK_NAME then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("CheckNickNameCmd:handleReceive ... errorCode .. " .. errorCode)
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end

		return true
	end

	if (self.callback) then self.callback(params) end
	
	return true
end

return CheckNickNameCmd