
local EGG_SMASHING_ALL  = "goldeggs.smashingall"
local EggSmashingAllCmd = class("EggSmashingCmd", LuaCommandBase)
local MSG_SMASHING_EGG_ALL = "MSG_SMASHING_EGG_ALL"

function EggSmashingAllCmd:create()
    local ret = EggSmashingAllCmd.new()
    MyPrint("EggSmashingAllCmd.create")
    ret:initWithName(EGG_SMASHING_ALL)
    return ret
end

function EggSmashingAllCmd:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= EGG_SMASHING_ALL) then
        return false
    end
    local tbl = dictToLuaTable(dict)
    dump(tbl,"EggSmashingAllCmd:handleReceive")   

    local params    = dict:objectForKey("params")    
    local data      = params:objectForKey("infoDic")
    local tmp       = dictToLuaTable(params)
    local step      = tmp.step
    dump(datmp,"EggSmashingAllCmd data")
    local params = dict:objectForKey("params")
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        MyPrint("BankProductsBuyCmd:handleReceive errorCode",pStr)
        CCCommonUtilsForLua:call("flyText",_lang(pStr))
    
    end 
    GameController:call("getInstance"):call("removeWaitInterface")
    local flag, paramstmp = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    GlobalDataCtr.setPlayerGold(tmp.gold)
    EggController:getInstance():setNowScore(tmp.allscore)
    EggController:getInstance():cacheStep(step)
    CCSafeNotificationCenter:postNotification(MSG_SMASHING_EGG_ALL,paramstmp)
    return true
end
return EggSmashingAllCmd