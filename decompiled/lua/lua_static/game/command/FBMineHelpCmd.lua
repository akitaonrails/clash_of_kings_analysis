FBMineHelpCmd = class("FBMineHelpCmd", LuaCommandBase)

function FBMineHelpCmd.create(server, gUid, fbName, callback)
  local ret = FBMineHelpCmd.new()
  ret:initWithName("mine.help")
  ret:putParam("server",CCInteger:create(server))
  ret:putParam("gUid",CCString:create(gUid))
  ret:putParam("fbName",CCString:create(fbName))
  ret.callback = callback
  return ret
end

function FBMineHelpCmd:handleReceive( dict )
	MyPrint("FBMineHelpCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "mine.help" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FBMineHelpCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	if (self.callback) then self.callback() end
	
	return true
end