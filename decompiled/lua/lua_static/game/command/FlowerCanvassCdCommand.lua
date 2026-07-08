local FlowerCanvassCdCommand = class("FlowerCanvassCdCommand", LuaCommandBase)

function FlowerCanvassCdCommand.create(uid)--, serverId)
	MyPrint("FlowerCanvassCdCommand.create ", uid)
	local ret = FlowerCanvassCdCommand.new()
	ret:initWithName("flower.canvass.cd")
	--ret.m_serverId = serverId
	ret:putParam("uid",CCString:create(uid))
	--ret:putParam("serverId",CCString:create(serverId))
	return ret
end

function FlowerCanvassCdCommand:handleReceive(dict)
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "flower.canvass.cd" then
		return false
	end
	MyPrint("FlowerCanvassCdCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then 
		return true
	end
	if params:objectForKey("errorCode") ~=nil then 
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FlowerCanvassCdCommand:handleReceive ... errorCode .." .. errorCode)
		return true
	end
	CCSafeNotificationCenter:call("postNotification", "GET_FLOWER_CANVASS_CD_COMMAND",params)
	return true
end
return FlowerCanvassCdCommand