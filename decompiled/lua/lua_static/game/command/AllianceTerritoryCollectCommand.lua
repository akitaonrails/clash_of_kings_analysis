-- 联盟建筑贮藏协议
local AllianceTerritoryCollectCommand = class("AllianceTerritoryCollectCommand", LuaCommandBase)

function AllianceTerritoryCollectCommand:create(uid)
    local ret = AllianceTerritoryCollectCommand.new()
    ret:initWithName("territory.collect")
    ret:putParam("uid", CCString:create(uid))
    return ret
end

function AllianceTerritoryCollectCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    
    return true
end

return AllianceTerritoryCollectCommand