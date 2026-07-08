local ComposeLuaCommand = class("ComposeLuaCommand", LuaCommandBase)

function ComposeLuaCommand.create(id, num)
	MyPrint("ComposeLuaCommand.create ", id, num)
  local ret = ComposeLuaCommand.new()
  ret:initWithName("item.compose2")
  ret:putParam("id",CCInteger:create(tonumber(id)))
  ret:putParam("count", CCInteger:create(tonumber(num)))
  return ret
end

function ComposeLuaCommand:handleReceive( dict )
	MyPrint("ComposeLuaCommand:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "item.compose2" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ComposeLuaCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	local itemlist = params:objectForKey("itemlist")
	if nil ~= itemlist then
		local cnt = itemlist:count()
		for i=1,cnt do
			local obj = itemlist:objectAtIndex(i - 1)
			ToolController:call("pushAddTool", obj)
		end
	end

	CCSafeNotificationCenter:call("postNotification", "notify_item_compose_end")
	
	return true
end

return ComposeLuaCommand