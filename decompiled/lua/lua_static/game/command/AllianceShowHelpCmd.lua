local ALLIANCE_AL_SHOWHELP = "al.showhelp"
local ALLIANCE_AL_HELPDATA_BACK = "al.helpdata.back"

local AllianceShowHelpCmd = class("AllianceShowHelpCmd", LuaCommandBase)

function AllianceShowHelpCmd.create()
  local ret = AllianceShowHelpCmd.new()
  ret:initWithName(ALLIANCE_AL_SHOWHELP)
  return ret
end

function AllianceShowHelpCmd:handleReceive( dict )
	MyPrint("AllianceShowHelpCmd:handleReceive")

	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= ALLIANCE_AL_SHOWHELP then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("AllianceShowHelpCmd:handleReceive ... errorCode .. " .. errorCode)
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end

		return true
	end

	CCSafeNotificationCenter:postNotification(ALLIANCE_AL_HELPDATA_BACK, params)
	
	return true
end

return AllianceShowHelpCmd