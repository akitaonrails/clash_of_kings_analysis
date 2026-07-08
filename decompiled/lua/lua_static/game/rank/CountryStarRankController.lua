-- 王国星级排行榜控制类
local CountryStarRankController = class("CountryStarRankController")
local _CountryStarRankController_ = _CountryStarRankController_ or nil

-------------------------------------------- 1.主界面信息 --------------------------------------------
local CountryStarRankCommand = class("CountryStarRankCommand", LuaCommandBase)
function CountryStarRankCommand:create()
    local ret = CountryStarRankCommand.new()
    ret:initWithName("kingdomStar.rank")
    return ret
end

function CountryStarRankCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("CountryStarRankCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgCountryStarRankCommand", params)
    return true
end
----------------------------------------------------------------------------------------

-----------------------------------------------------------------
function CountryStarRankController.getInstance()
    if not _CountryStarRankController_ then
        _CountryStarRankController_ = CountryStarRankController.new()
    end
    return _CountryStarRankController_
end

function CountryStarRankController:ctor()
    
end

function CountryStarRankController:purge()
	
end

-- 请求命令
function CountryStarRankController:requestData(type)
    local reqCmd = nil 
    if type == 1 then
        reqCmd = CountryStarRankCommand:create()
    end
    if reqCmd then
        reqCmd:send()
    end
end

function CountryStarRankController:isMyCountry(serverId) 
    local isMyCountry = false
    if serverId == GlobalData:call("getPlayerInfo"):getProperty("selfServerId") then
        isMyCountry = true
    end
    return isMyCountry
end

function CountryStarRankController:getMyCountryRank(rankData) 
    local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
    local rank = 0
    for i=1, #rankData do
        local serverId = tonumber(rankData[i].serverId) or 0
        if  serverId == selfServerId then
            rank = i
        end
    end 
    return rank
end

return CountryStarRankController
