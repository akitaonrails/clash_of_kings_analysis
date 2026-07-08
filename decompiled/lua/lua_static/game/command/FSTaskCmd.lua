FSTaskCmd = class("FSTaskCmd", LuaCommandBase)

function FSTaskCmd.create(platform)
  local ret = FSTaskCmd.new()
  ret:initWithName("praise.receive")
  ret:putParam("platforom",CCInteger:create(platform))
  --ret.callback=func
  return ret
end

function FSTaskCmd:handleReceive( dict )
	MyPrint("FSTaskCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "praise.receive" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FSTaskCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end
	return true
end