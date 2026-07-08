--[[ 
    争霸排行榜控制类
    2020.6.22   Awen
 ]]
local DominationRankController = class("DominationRankController")
local instance = instance or nil

-------------------------------------------- 1.主界面信息 --------------------------------------------
local DominationRankInfoCmd = class("DominationRankInfoCmd", LuaCommandBase)
function DominationRankInfoCmd:req(params)
    local ret = DominationRankInfoCmd.new()
    ret:initWithName("nrank.info")
    ret:putParam("type", CCString:create("real_country_power"))
    ret:putParam("selfId", CCString:create(params.selfId))
    ret:send()
end

function DominationRankInfoCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("DominationRankView:refreshView", params)
    return true
end

-----------------------------------------------------------------
function DominationRankController.getInstance()
    if not instance then
        instance = DominationRankController.new()
    end
    return instance
end

function DominationRankController:reqData(type)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    DominationRankInfoCmd:req({selfId = playerInfo:call("getRegCountry")})
end

function DominationRankController:getRegCountry()
    
end

return DominationRankController