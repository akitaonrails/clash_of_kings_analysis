local EGG_RANK_LIST_ALL = "goldeggs.rankAll" --全服排行
local EGG_RANK_ONE      = "goldeggs.rank" --本服排行
local EggRankListCmd = class("EggRankListCmd", LuaCommandBase)
local MSG_GET_EGG_RANK_LIST = "MSG_GET_EGG_RANK_LIST"

function EggRankListCmd:create(type)
    local ret = EggRankListCmd.new()
    MyPrint("EggRankListCmd.create")
    if type == 8 then 
        ret:initWithName(EGG_RANK_ONE)
    else
        ret:initWithName(EGG_RANK_LIST_ALL)
    end
    self.m_type = type
    return ret
end

function EggRankListCmd:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= EGG_RANK_LIST_ALL and dict:valueForKey("cmd"):getCString() ~= EGG_RANK_ONE) then
        MyPrint("EggRankListCmd",dict:valueForKey("cmd"):getCString())
        return false
    end
    MyPrint("EggRankListCmd:handleReceive")
    local tbl  = dictToLuaTable(dict)
    dump(tbl,"EggRankListCmd")

  
    -- local arca = require("game.command.AllRankCommandAux")
    local arrayKey = "serverRanking"
    if self.m_type == 9 then 
        arrayKey = "allRank"
    end

    local params = dict:objectForKey("params")
    if nil == params then
        --dump("GoldBoxRankCmd.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    if dict:valueForKey("cmd"):getCString() == EGG_RANK_ONE then 
        CCSafeNotificationCenter:postNotification("MSG_GET_EGG_RANK_LIST",params)
    elseif dict:valueForKey("cmd"):getCString() == EGG_RANK_LIST_ALL then
        CCSafeNotificationCenter:postNotification("MSG_GET_EGG_RANK_LIST_ALL",params)
    end 
    -- return arca:playerHandleReceive(self, dict, arrayKey)
 
end
return EggRankListCmd