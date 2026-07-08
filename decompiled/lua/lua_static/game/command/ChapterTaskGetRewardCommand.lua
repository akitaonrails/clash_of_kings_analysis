local STORY_TASK_REWARD = "story.task.reward"
local MSG_GET_TASK_REWARD = "MSG_GET_TASK_REWARD"
local ChapterTaskGetRewardCommand = class("ChapterTaskGetRewardCommand", LuaCommandBase)


function ChapterTaskGetRewardCommand:create(task_id)
    local ret = ChapterTaskGetRewardCommand.new()
    ret:initWithName(STORY_TASK_REWARD)
    self.m_id = task_id
    ret:putParam("id",CCInteger:create(task_id))
    return ret
end

function ChapterTaskGetRewardCommand:handleReceive(dict)
    local tbl = dictToLuaTable(dict)
    dump(tbl,"ChapterTaskGetRewardCommand")

    if (dict:valueForKey("cmd"):getCString() ~= STORY_TASK_REWARD) then
        return false
    end
   
    local task_id = dict:objectForKey("infoDic") 
    local params  = dict:objectForKey("params")
    if params == nil then
        return true
    end
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        if CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog",pStr) then
            CCCommonUtilsForLua:call("flyText",_lang(pStr))
        end
     else
        local arr = params:objectForKey("award")
        local data  = dictToLuaTable(params)
        local task_id = data.infoDic.id
        MyPrint("ChapterTaskGetRewardCommand:arr",arr,self.m_id)
        if(arr) then
            RewardController:call("getInstance"):call("retReward",arr)
            -- ChapterController.getInstance():updateReward(arr)
        end
        ChapterController.getInstance():completeTask(task_id)
        CCSafeNotificationCenter:postNotification(MSG_GET_TASK_REWARD)
    end
    
    return true
end
return ChapterTaskGetRewardCommand