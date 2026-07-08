--[[
    ChapterTasks 单任务领奖命令
    协议：get.task.reward
]]
local ChapterTasksGetRewardCommand = class("ChapterTasksGetRewardCommand", LuaCommandBase)

local CMD_NAME = "chapterTask.taskReward"

-- 发送单任务领奖请求。
function ChapterTasksGetRewardCommand:create(taskId)
    GameController:call("getInstance"):call("showWaitInterface")

    local ret = ChapterTasksGetRewardCommand.new()
    ret:initWithName(CMD_NAME)
    ret.m_taskId = tostring(taskId or "")
    ret:putParam("taskId", CCString:create(ret.m_taskId))
    return ret
end

-- 处理单任务领奖回包，并把完整章节进度转交给 ChapterTasksMgr 统一收口。
function ChapterTasksGetRewardCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")

    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then
        self:notifyRefresh("")
        return tbl
    end

    local mgr = require("game.ChapterTasks.ChapterTasksMgr").getInstance()
    mgr:handleTaskRewardSuccess(tbl)
    return true
end

-- 解析失败时也通知界面刷新，避免按钮长时间停留在请求中状态。
function ChapterTasksGetRewardCommand:notifyRefresh(taskId)
    local mgr = require("game.ChapterTasks.ChapterTasksMgr").getInstance()
    CCSafeNotificationCenter:postNotification(mgr:getTaskRewardNotifyKey(), CCString:create(tostring(taskId or "")))
end

return ChapterTasksGetRewardCommand
