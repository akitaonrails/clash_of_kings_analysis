local OPEN_DAILY_TASK = "daily.task.info"

local OpenDailyTaskCommand = class("OpenDailyTaskCommand", LuaCommandBase)

function OpenDailyTaskCommand.create(type)
    local ret = OpenDailyTaskCommand.new()
    ret.type = type
    ret:initWithName(OPEN_DAILY_TASK)
    return ret
end

function OpenDailyTaskCommand:handleReceive(dict)
    MyPrint("OpenDailyTaskCommand:handleRecieve",tostring(dict:valueForKey("cmd")))
    if (dict:valueForKey("cmd"):getCString() ~= OPEN_DAILY_TASK) then
        return false
    end
    local params= dict:objectForKey("params")
    if params == nil then
        return true
    end
    local dict =  dictToLuaTable(dict)
    dump(dict,"OpenDailyTaskCommand dict")
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        if CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog",pStr) then
            CCCommonUtilsForLua:call("flyText",_lang(pStr))
        end
        CCSafeNotificationCenter:postNotification("MSG_RecommendClick", 0)
     else
        DailyTaskController.getInstance():setTaskNum(dict.params.allianceTaskNum)
        DailyTaskController.getInstance():setbOxOpenIndex(dict.params.newDailyTaskBoxRewardState)
        local arr = params:objectForKey("dailyTaskList")
        -- MyPrint("OpenDailyTaskCommand:arr",arr:count())
        if(arr) then
            DailyTaskController.getInstance():initDailyTask(arr)
            local boxId = params:valueForKey("newDailyTaskBoxRewardId"):getCString()
            local state = params:valueForKey("newDailyTaskBoxRewardState"):intValue()
            DailyTaskController.getInstance().boxId = boxId
            DailyTaskController.getInstance().boxState = state
            DailyTaskController.getInstance():getTodayBoxRewardId(boxId)
             MyPrint("MSG_OPEN_DAILY_TASK and type ",self.type )
              CCSafeNotificationCenter:postNotification("MSG_OPEN_DAILY_TASK")
            -- if self.type == 2 then
                -- package.loaded["game.Tavern.DailyTaskView"] = nil
                -- local view = require("game.Tavern.DailyTaskView"):create()
                -- PopupViewController:addPopupInView(view)
               
               
            -- end/
        end
    end
    return true
end
return OpenDailyTaskCommand