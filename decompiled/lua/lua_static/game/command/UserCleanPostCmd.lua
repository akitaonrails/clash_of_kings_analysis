UserCleanPostCmd = class("UserCleanPostCmd", LuaCommandBase)

function UserCleanPostCmd.create()
  local ret = UserCleanPostCmd.new()
  ret:initWithName("user.clean.post")
  return ret
end

function UserCleanPostCmd:handleReceive( dict )
	MyPrint("UserCleanPostCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "user.clean.post" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("UserCleanPostCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end
	return true
end