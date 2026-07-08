local FLOWER_CANVASS_COMMAND = "flower.canvass"
local FlowerCanvassCommand = class("FlowerCanvassCommand", LuaCommandBase)

function FlowerCanvassCommand.create(uid)
	MyPrint("FlowerCanvassCommand.create ",uid)
	local ret = FlowerCanvassCommand.new()
	ret:initWithName(FLOWER_CANVASS_COMMAND)
	ret.m_uid = uid
	ret:putParam("uid",CCString:create(uid))
	ret:putParam("post",CCInteger:create(33))
	return ret
end

function FlowerCanvassCommand:handleReceive(dict)
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "flower.canvass" then
		return false
	end
	MyPrint("FlowerCanvassCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then 
		return true
	end
	if params:objectForKey("errorCode") ~=nil then 
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		MyPrint("FlowerCanvassCdCommand:handleReceive ... errorCode .." .. errorCode)
		return true
	end
	CCSafeNotificationCenter:call("postNotification", "GET_FLOWER_CANVASS_COMMAND",params)
	return true
end
return FlowerCanvassCommand