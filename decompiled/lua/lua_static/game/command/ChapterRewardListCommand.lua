local STORY_TASK_REWARD = "story.task.info"
local MSG_REFRESH_STORY_REWARD = "MSG_REFRESH_STORY_REWARD"


local ChapterTaskGetRewardCommand = class("ChapterRefreshCommand", LuaCommandBase)

function ChapterTaskGetRewardCommand:create()
    local ret = ChapterTaskGetRewardCommand.new()

    ret:initWithName(STORY_TASK_REWARD)
    return ret
end

function ChapterTaskGetRewardCommand:handleReceive(dict)
    local tbl = dictToLuaTable(dict)
    dump(tbl,"ChapterTaskGetRewardCommand")

    if (dict:valueForKey("cmd"):getCString() ~= STORY_TASK_REWARD) then
        return false
    end
     MyPrint("ChapterTaskGetRewardCommand:handleReceive")

   local params= dict:objectForKey("params")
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
        MyPrint("DailyTaskRewardCommand:arr",arr,self.m_id)
        if(arr) then
            RewardController:call("getInstance"):call("retReward",arr)
            ChapterController.getInstance():updateReward(arr)
        end
        local task_id = params:objectForKey("infoDic")
    end
    return true
end
return ChapterTaskGetRewardCommand