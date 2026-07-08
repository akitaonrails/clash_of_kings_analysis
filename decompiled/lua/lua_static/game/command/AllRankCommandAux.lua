--@author: mm
--@date: 2016-12-16
--@desc: 全部排行榜的通用处理，分别player与alliance，在多个rank cmd中调用。

--pre decl
--pre decl
local print = print
local loprint = function(...)
    -- print(...)
end

local gd = GlobalData:call("shared")
local ALLIANCE_RANK = "alliance.rank"
local PLAYER_RANK = "server.rank"
local GLOBAL_RANK = "global.rank"

--class
local AllRankCommandAux = {}

--functions
--bool | LuaCommand, Dict, string:即取哪个key的object当array, bool:这是GetFlowerRankListCommand专属，他为何有个特殊的changeTime呢...
function AllRankCommandAux:playerHandleReceive(cmd, dict, arrKey, isCt)
    loprint("AllRankCommandAux:playerHandleReceive | cmd/dict/arrKey,isCt=", cmd, dict, arrKey, isCt)

    local flag, params = cmd:parseMsg(dict)
    loprint("AllRankCommandAux:playerHandleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then 
        return flag
    end

    loprint("AllRankCommandAux:playerHandleReceive | processing")
    local gd = GlobalData:call("shared")
    local rankListInfo = gd:getProperty("rankListInfo")
    local time = params:valueForKey("refreshTime"):doubleValue() / 1000 --int
    if isCt then
        time = gd:call("changeTime", time)
    end
    if (params:objectForKey("selfRanking")) then
        rankListInfo:setProperty("playerRank", params:valueForKey("selfRanking"):intValue())
    end
    rankListInfo:call("clearPlayerRankList")

    local array = flag[arrKey]
    local savedArray = {} --必须保存一份并反传给C了。
    -- dump(array, "AllRankCommandAux:playerRankList")

    for i = 1, #array, 1 do
        local goodsDic =  luaToDict(array[i])
        -- std:string uid = goodsDic:valueForKey("uid"):getCString()
        local info = PlayerRankInfo:call("create") --PlayerRankInfo*
        info:call("update", goodsDic, time)
        local ref = tolua.cast(info, "cc.Ref")
        ref:retain()
        savedArray[i] = info
    end
    --最后的推送！
    rankListInfo:setProperty("playerRankList", savedArray)

    CCSafeNotificationCenter:postNotification(PLAYER_RANK)

    return true
end

--参数同上。
function AllRankCommandAux:allianceHandleReceive(cmd, dict, arrKey)
    loprint("AllRankCommandAux:allianceHandleReceive | cmd/dict/arrKey,isCt=", cmd, dict, arrKey, isCt)
    if cmd == nil or dict == nil or arrKey == nil then
        return false
    end

    local flag, params = cmd:parseMsg(dict)
    loprint("AllRankCommandAux:allianceHandleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then 
        return flag
    end

    loprint("AllRankCommandAux:allianceHandleReceive | processing")
    local gd = GlobalData:call("shared")
    local rankListInfo = gd:getProperty("rankListInfo")
    -- local time = params:valueForKey("refreshTime"):doubleValue() / 1000
    if (params:objectForKey("selfRanking")) then
        rankListInfo:setProperty("allianceRank", params:valueForKey("selfRanking"):intValue())
    end
    rankListInfo:call("clearAllianceRankList")

    local array = flag[arrKey]
    local savedArray = {} --必须保存一份并反传给C了。
    -- dump(array, "AllRankCommandAux:allianceRankList")

    for i = 1, #array, 1 do
        local goodsDic =  luaToDict(array[i])
        -- std:string uid = goodsDic:valueForKey("uid"):getCString()
        local info = AllianceRankInfo:call("create") --PlayerRankInfo*
        info:call("update", goodsDic)
        local ref = tolua.cast(info, "cc.Ref")
        ref:retain()
        savedArray[i] = info
    end
    --最后的推送！
    loprint("allianceRankList | type=", type(savedArray), ", len=", #savedArray)
    rankListInfo:setProperty("allianceRankList", savedArray)

    CCSafeNotificationCenter:postNotification(ALLIANCE_RANK)

    return true
end

--全服排行
function AllRankCommandAux:globalHandleReceive(cmd, dict, arrKey)
    loprint("AllRankCommandAux:allianceHandleReceive | cmd/dict/arrKey,isCt=", cmd, dict, arrKey, isCt)
    if cmd == nil or dict == nil or arrKey == nil then
        return false
    end

    local flag, params = cmd:parseMsg(dict)
    loprint("AllRankCommandAux:allianceHandleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then 
        return flag
    end

    loprint("AllRankCommandAux:allianceHandleReceive | processing")
    local gd = GlobalData:call("shared")
    local rankListInfo = gd:getProperty("rankListInfo")
    -- local time = params:valueForKey("refreshTime"):doubleValue() / 1000
    if (params:objectForKey("myGRank")) then
        rankListInfo:setProperty("globalRank", params:valueForKey("myGRank"):intValue())
        rankListInfo:call("clearGlobalRankList")
    end
    --是否隐藏
    if (params:objectForKey("myHide")) then
        rankListInfo:setProperty("isHideName", params:valueForKey("myHide"):boolValue())
    end

    local array = flag[arrKey]
    local savedArray = {} --必须保存一份并反传给C了。
    -- dump(array, "AllRankCommandAux:allianceRankList")

    for i = 1, #array, 1 do
        local goodsDic =  luaToDict(array[i])
        -- std:string uid = goodsDic:valueForKey("uid"):getCString()
        local info = PlayerRankInfo:call("create") --PlayerRankInfo*
        info:call("update", goodsDic)
        local ref = tolua.cast(info, "cc.Ref")
        ref:retain()
        savedArray[i] = info
    end
    --最后的推送！
    loprint("allianceRankList | type=", type(savedArray), ", len=", #savedArray)
    rankListInfo:setProperty("globalRankList", savedArray)

    return true
end

return AllRankCommandAux

