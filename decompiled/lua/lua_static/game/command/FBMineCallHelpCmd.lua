FBMineCallHelpCmd = class("FSTaskCmd", LuaCommandBase)

function FBMineCallHelpCmd.create(uid, server, fbName)
  local ret = FBMineCallHelpCmd.new()
  ret:initWithName("mine.callHelp")
  ret:putParam("uid", CCString:create(uid))
  ret:putParam("servers", CCString:create(server))
  ret:putParam("fbName", CCString:create(fbName))
  --ret.callback=func
  return ret
end

function FBMineCallHelpCmd:handleReceive( dict )
	MyPrint("FBMineCallHelpCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "mine.callHelp" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FBMineCallHelpCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end
	return true
end