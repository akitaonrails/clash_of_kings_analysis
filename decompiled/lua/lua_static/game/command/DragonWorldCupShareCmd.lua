local DragonWorldCupShareCmd = class("DragonWorldCupShareCmd", LuaCommandBase)

function DragonWorldCupShareCmd.create()
  local ret = DragonWorldCupShareCmd.new()
  ret:initWithName("worldcup.share")
  return ret
end

function DragonWorldCupShareCmd:handleReceive( dict )
	MyPrint("DragonWorldCupShareCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "worldcup.share" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonWorldCupShareCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end


	return true
end

return DragonWorldCupShareCmd
