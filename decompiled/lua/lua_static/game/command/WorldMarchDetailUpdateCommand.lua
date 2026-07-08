
local MARCH_DETAIL_UPDATE_COMMAND = "world.get.march"
local GET_MARCH_DETAIL_UPDATE_COMMAND = "GET_MARCH_DETAIL_UPDATE_COMMAND"
local WorldMarchDetailUpdateCommand = class("WorldMarchDetailUpdateCommand", LuaCommandBase)

function WorldMarchDetailUpdateCommand:create(uuid)
	local ret = WorldMarchDetailUpdateCommand.new()
    ret:initWithName(MARCH_DETAIL_UPDATE_COMMAND)
	ret.m_uuid = uuid
	ret:putParam("uuid",CCString:create(uuid))
	return ret
end

function WorldMarchDetailUpdateCommand:handleReceive( dict )
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "world.get.march" then
        return false
    end

    MyPrint("WorldMarchDetailUpdateCommand:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        dump("WorldMarchDetailUpdateCommand.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        dump("WorldMarchDetailUpdateCommand.create errorCode...")
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    CCSafeNotificationCenter:call("postNotification", GET_MARCH_DETAIL_UPDATE_COMMAND, params)
    return true
end

return WorldMarchDetailUpdateCommand
