local ALLIANCE_AL_RENDER_HELP = "al.renderhelp"

local AllianceRenderHelpCmd = class("AllianceRenderHelpCmd", LuaCommandBase)

function AllianceRenderHelpCmd.create(helpId)
  local ret = AllianceRenderHelpCmd.new()
  ret:initWithName(ALLIANCE_AL_RENDER_HELP)
  ret:putParam("helpId", CCString:create(helpId))
  return ret
end

function AllianceRenderHelpCmd:handleReceive( dict )
	MyPrint("AllianceRenderHelpCmd:handleReceive")

	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= ALLIANCE_AL_RENDER_HELP then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("AllianceRenderHelpCmd:handleReceive ... errorCode .. " .. errorCode)
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end

		return true
	end
	
	return true
end

return AllianceRenderHelpCmd