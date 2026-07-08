local EGG_SMASHING_INFO = "goldeggs.smashing"
local EGG_SMASHING_ALL  = "goldeggs.smashingall"
local EggSmashingCmd = class("EggSmashingCmd", LuaCommandBase)
local MSG_SMASHING_EGG = "MSG_SMASHING_EGG"

function EggSmashingCmd:create(index,order)
    local ret = EggSmashingCmd.new()
    MyPrint("EggSmashingCmd.create")

    ret:initWithName(EGG_SMASHING_INFO)
 
    ret:putParam("pos",CCInteger:create(index))
    return ret
end

function EggSmashingCmd:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= EGG_SMASHING_INFO) then
        return false
    end
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl = dictToLuaTable(dict)
    dump(tbl,"EggSmashingCmd:handleReceive")   

    local params    = dict:objectForKey("params")    
    local data      =  params:objectForKey("infoDic")
    local tmp       = dictToLuaTable(data)
    local  egg_index= tonumber(tmp["pos"]) + 1 --从0开始
    
    local reward    = params:objectForKey("reward")
    local freetime  = tbl.params.freetimes
    local left_gold = tbl.gold --shengyujinbi 

    local flag, paramstmp = self:parseMsg(dict)
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        MyPrint("BankProductsBuyCmd:handleReceive errorCode",pStr)
        CCCommonUtilsForLua:call("flyText",_lang(pStr))
    end 
    if freetime ~= nil then 
        EggController:getInstance():setFreeTime(freetime)
    else
        EggController:getInstance():setFreeTimeRecord(1)
    end
    GlobalDataCtr.setPlayerGold(tbl.params.gold)
    EggController:getInstance():setNowScore(tbl.params.allscore)
    EggController:getInstance():setEggOpenInList(egg_index)
    CCSafeNotificationCenter:postNotification(MSG_SMASHING_EGG,paramstmp)
    return true
end
return EggSmashingCmd