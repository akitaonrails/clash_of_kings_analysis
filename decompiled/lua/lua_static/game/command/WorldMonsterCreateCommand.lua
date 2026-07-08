local WorldMonsterCreateCommand = class("WorldMonsterCreateCommand", LuaCommandBase)

function WorldMonsterCreateCommand.create(index, itemId)
	MyPrint("WorldMonsterCreateCommand.create", index, itemId)
    local ret = WorldMonsterCreateCommand.new()
    ret:initWithName("create.boss")
    ret:putParam("num", CCInteger:create(1))
    ret:putParam("pointIndex", CCInteger:create(tonumber(index)))
    ret.index = tonumber(index)
    itemId = tonumber(itemId)
    ret.itemId = itemId
    local tinfo = ToolController:call("getToolInfoByIdForLua", itemId)
    if tinfo ~= nil then
    	local uuid = tinfo:getProperty("uuid")
    	ret:putParam("uuid", CCString:create(uuid))
    end

    return ret
end

function WorldMonsterCreateCommand:handleReceive( dict )
	MyPrint("WorldMonsterCreateCommand:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "create.boss" then
		return false
	end
	MyPrint("WorldMonsterCreateCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("WorldMonsterCreateCommand:handleReceive ... errorCode .. " .. errorCode)

		-- 152231  您已在{0}放置了守护人偶，不可重复放置！请待人偶消失后，再使用该契约！
		if errorCode == "152231" then
			local point = WorldController:call("getPointByIndex", tonumber(self.index))
			local para = "(" .. tostring(point.x) .. ", " .. tostring(point.y) .. ")"
			CCCommonUtilsForLua:call("flyText", getLang(errorCode, para))
			return true
		end

		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	-- 扣除道具 
	local tinfo = ToolController:call("getToolInfoByIdForLua", self.itemId)
	if nil ~= tinfo then
		local cnt = tinfo:call("getCNT")
		cnt = cnt - 1
		cnt = math.max(0, cnt)
		tinfo:call("setCNT", cnt)
	end
	CCSafeNotificationCenter:call("postNotification", "msg_refreash_tool_data", CCInteger:create(self.itemId))

	-- 164447=放置成功
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("164447"))

	CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")

	return true
end

return WorldMonsterCreateCommand