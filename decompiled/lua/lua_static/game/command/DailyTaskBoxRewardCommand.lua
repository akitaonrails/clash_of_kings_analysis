local DAILY_TASK_BOX_REWARD_GET = "daily.task.box.reward"
local MSG_GET_BOX_REWARD_BACK = "MSG_GET_BOX_REWARD_BACK"

local DailyTaskBoxRewardCommand = class("DailyTaskBoxRewardCommand", LuaCommandBase)

function DailyTaskBoxRewardCommand.create(itemId,index)
    local ret = DailyTaskBoxRewardCommand.new()
    ret.m_id = itemId
    ret.m_index = index
    ret:initWithName(DAILY_TASK_BOX_REWARD_GET)
    -- ret:putParam("id", CCInteger:create(tonumber(itemId)))
    return ret
end

function DailyTaskBoxRewardCommand:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= DAILY_TASK_BOX_REWARD_GET) then
        return false
    end
    local tbl = dictToLuaTable(dict)
    dump(tbl,"DailyTaskRewardCommand:handleReceive")  
    local params= dict:objectForKey("params")
    if params == nil then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        if CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog",pStr) then
            CCCommonUtilsForLua:call("flyText",_lang(pStr))
        end
        CCSafeNotificationCenter:postNotification("MSG_RecommendClick", 0)
     else
        local arr = params:objectForKey("award")
        if(arr) then
            RewardController:call("getInstance"):call("retReward",arr)
            DailyTaskController.getInstance().boxState=1
        end
        -- local nowIndex = DailyTaskController.getInstance():getBoxRewardIndex()
        -- DailyTaskController.getInstance():setbOxOpenIndex(nowIndex + 1)
         DailyTaskController.getInstance():setbOxOpenIndex(tbl.params.newDailyTaskBoxRewardState)
        CCSafeNotificationCenter:postNotification(MSG_GET_BOX_REWARD_BACK,CCString:create( self.m_index))
    end
    return true
end
return DailyTaskBoxRewardCommand