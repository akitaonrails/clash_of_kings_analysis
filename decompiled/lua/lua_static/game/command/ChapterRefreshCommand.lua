local STORY_TASK_INFO = "story.task.info"
local MSG_GET_TASK_INFO = "MSG_GET_TASK_INFO"
local ChapterRefreshCommand = class("ChapterRefreshCommand", LuaCommandBase)

function ChapterRefreshCommand:create()
    local ret = ChapterRefreshCommand.new()
    MyPrint("ChapterRefreshCommand.create")
    ret:initWithName(STORY_TASK_INFO)
    return ret
end

function ChapterRefreshCommand:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= STORY_TASK_INFO) then
        return false
    end
     MyPrint("ChapterRefreshCommand:handleReceive")
    local tbl = dictToLuaTable(dict)
    ChapterController.getInstance():praseData(dict)
    CCSafeNotificationCenter:postNotification(MSG_GET_TASK_INFO)
    return true
end
return ChapterRefreshCommand