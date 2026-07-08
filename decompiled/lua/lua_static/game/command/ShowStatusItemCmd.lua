local ShowStatusItemCmd = class("ShowStatusItemCmd", LuaCommandBase)

function ShowStatusItemCmd.create(callback)
	local ret = ShowStatusItemCmd.new()
	ret:initWithName("show.status.item")
	ret.callback = callback
	return ret
end

function ShowStatusItemCmd:handleReceive( dict )
	MyPrint("ShowStatusItemCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "show.status.item" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ShowStatusItemCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	ToolController:call("getInstance"):setProperty("m_statusItems", {})
	local arr = params:objectForKey("statusItems")
	if arr then
		local temp = {}
		local num = arr:count()
		for i = 0, num - 1 do
			local dic = arr:objectAtIndex(i)
			local _type = dic:valueForKey("type2"):intValue()
			temp[_type] = dic
		end

		ToolController:call("getInstance"):setProperty("m_statusItems", temp)
	end
	CCSafeNotificationCenter:postNotification("status.item.refresh", params)

	return true
end

return ShowStatusItemCmd