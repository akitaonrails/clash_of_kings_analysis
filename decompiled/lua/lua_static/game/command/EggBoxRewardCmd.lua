local EGG_BOX_GET_REWARD = "goldeggs.scorereward" --全服排行
local EggBoxRewardCmd = class("EggBoxRewardCmd", LuaCommandBase)
local MSG_GET_BOX_REWARD = "MSG_GET_BOX_REWARD"

function EggBoxRewardCmd:create(index)
    local ret = EggBoxRewardCmd.new()
    MyPrint("EggBoxRewardCmd.create")
    ret:initWithName(EGG_BOX_GET_REWARD)
    ret:putParam("pos",CCInteger:create(index))
    return ret
end

function EggBoxRewardCmd:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= EGG_BOX_GET_REWARD) then
        return false
    end
    MyPrint("EggBoxRewardCmd:handleReceive")
    local tbl = dictToLuaTable(dict)
    dump(tbl,"EggBoxRewardCmd")   
    CCSafeNotificationCenter:postNotification(MSG_GET_BOX_REWARD)
    if tbl.params.reward == nil then 
        return true 
    end 
    local rwdArr = luaToArray(tbl.params.reward)
    RewardController:call("retReward", rwdArr)
    return true
end
return EggBoxRewardCmd