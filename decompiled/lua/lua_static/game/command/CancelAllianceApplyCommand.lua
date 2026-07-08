local CANCEL_APPLY = "al.cancelapply"

local CancelAllianceApplyCommand = class("CancelAllianceApplyCommand", LuaCommandBase)

function CancelAllianceApplyCommand.create(allianceId,callback)
  local ret = CancelAllianceApplyCommand.new()
  ret:initWithName(CANCEL_APPLY)
  ret:putParam("allianceId", CCString:create(allianceId))
  ret.cmdCallback = callback
  return ret
end

function CancelAllianceApplyCommand:handleReceive( dict )
	MyPrint("CancelAllianceApplyCommand:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CANCEL_APPLY then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if (params:objectForKey("errorCode") ~= nil) then
		local errorCode = params:valueForKey("errorCode")
		MyPrint("CancelAllianceApplyCommand:handleReceive ... errorCode .. " .. errorCode)
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end
	else
		self.cmdCallback(params)
	end	
	return true
end

return CancelAllianceApplyCommand