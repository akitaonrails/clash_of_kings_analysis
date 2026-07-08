local GetTreasureFamInfoCmd = class("GetTreasureFamInfoCmd", LuaCommandBase)
function GetTreasureFamInfoCmd.create(name)
    MyPrint("GetTreasureFamInfoCmd.create")
    local ret = GetTreasureFamInfoCmd.new()
    ret:initWithName("get.treasureFam.info")
    return ret
end

function GetTreasureFamInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("GetTreasureFamInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_main_refresh", params)
    return true
end
------------------------
local GetTreasureFamShopCmd = class("GetTreasureFamInfoCmd", LuaCommandBase)
function GetTreasureFamShopCmd.create(  )
    local ret = GetTreasureFamInfoCmd.new()
    ret:initWithName("open.treasureFam.shop")
    return ret
end


function GetTreasureFamShopCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("GetTreasureFamShopCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_shop_refresh", params)
    return true
end
------------------------
local BuyTreasureFamItemCmd = class("GetTreasureFamInfoCmd", LuaCommandBase)
function BuyTreasureFamItemCmd.create( itemId )
    local ret = BuyTreasureFamItemCmd.new()
    ret:initWithName("exchange.treasureFam.goods")
    ret:putParam("itemID", CCString:create(itemId))
    return ret
end

function BuyTreasureFamItemCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("BuyTreasureFamItemCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_shop_refresh",params)

    return true
end
-------------------------
local ResetTreasureFamCmd = class("GetTreasureFamInfoCmd", LuaCommandBase)
function ResetTreasureFamCmd.create(  )
    local ret = ResetTreasureFamCmd.new()
    ret:initWithName("reset.treasureFam")
    return ret
end

function ResetTreasureFamCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("ResetTreasureFamCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    return true
end
---------------------------
local SearchingTreasureFamCmd = class("GetTreasureFamInfoCmd", LuaCommandBase)
function SearchingTreasureFamCmd.create(  )
    local ret = SearchingTreasureFamCmd.new()
    ret:initWithName("searching.treasureFam")
    return ret
end

function SearchingTreasureFamCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("ResetTreasureFamCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("goto_next_treasure_fam_view", params)
    return true
end

-------------------------
local GetTreasureMineInfoCmd = class("GetTreasureFamInfoCmd", LuaCommandBase)
function GetTreasureMineInfoCmd.create( mineId )
    local ret = GetTreasureMineInfoCmd.new()
    ret:initWithName("get.treasureFam.mine.info")
    ret:putParam("mindID", CCString:create(mineId))
    return ret
end

function GetTreasureMineInfoCmd.handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("ResetTreasureFamCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("set_treasure_mine_info", params)
    return true
end