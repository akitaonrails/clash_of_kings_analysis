local DAILY_TASK_REWARD_GET = "daily.task.reward"
local MSG_GET_REWARD_BACK = "MSG_GET_REWARD_BACK"
local DailyTaskRewardCommand = class("DailyTaskRewardCommand", LuaCommandBase)


function DailyTaskRewardCommand.create(itemId,tasktype)
    local ret = DailyTaskRewardCommand.new()
    ret.m_id = itemId
    ret.type = type
    ret:initWithName(DAILY_TASK_REWARD_GET)
    ret:putParam("id", CCInteger:create(tonumber(itemId)))
    ret:putParam("type", CCInteger:create(tonumber(tasktype)))
    MyPrint("task type =",tasktype,"tassk id",itemId)
    return ret
end

function DailyTaskRewardCommand:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= DAILY_TASK_REWARD_GET) then
        return false
    end
    local params= dict:objectForKey("params")
    if params == nil then
        return true
    end
    local tbl = dictToLuaTable(dict)
    dump(tbl,"DailyTaskRewardCommand:handleReceive")   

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
            DailyTaskController.getInstance():updateTask(self.m_id)
        end
        local nowPoint = DailyTaskController.getInstance():getTaskNumCompleted()
         DailyTaskController.getInstance():setTaskNum(nowPoint + 1)
        CCSafeNotificationCenter:postNotification(MSG_GET_REWARD_BACK)
    end
    
    return true
end
return DailyTaskRewardCommand