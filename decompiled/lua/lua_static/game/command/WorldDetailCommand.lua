local MARCH_DETAIL_COMMAND = "world.get.detail"
local GET_WORLD_DETAIL_CMD_BACK = "GET_WORLD_DETAIL_CMD_BACK"
local WorldDetailCommand = class("WorldDetailCommand", LuaCommandBase)

function WorldDetailCommand:create(index, serverId, callBack)
	local ret = WorldDetailCommand.new()
    ret:initWithName(MARCH_DETAIL_COMMAND)
	ret.m_index = index
    ret.m_serverId = serverId
    ret:putParam("point",CCInteger:create(index))
	ret:putParam("serverId",CCInteger:create(serverId))
    ret.callBack = callBack
	return ret
end

function WorldDetailCommand:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "world.get.detail" then
        return false
    end

    MyPrint("WorldDetailCommand:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        dump("WorldDetailCommand.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        dump("WorldDetailCommand.create errorCode...")
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    if self.callBack then
        self.callBack(tbl)
    end
    
    CCSafeNotificationCenter:call("postNotification", GET_WORLD_DETAIL_CMD_BACK, params)
    return true
end

return WorldDetailCommand