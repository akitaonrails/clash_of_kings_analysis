--[[
    ChapterTasks 章节总奖励领奖命令
    协议：get.ChapterTasks.reward
]]
local ChapterTasksGetChapterRewardCommand = class("ChapterTasksGetChapterRewardCommand", LuaCommandBase)

local CMD_NAME = "chapterTask.chapterReward"

-- 发送章节奖励领奖请求。
function ChapterTasksGetChapterRewardCommand:create(chapterId)
    GameController:call("getInstance"):call("showWaitInterface")

    local ret = ChapterTasksGetChapterRewardCommand.new()
    ret:initWithName(CMD_NAME)
    ret.m_chapterId = tostring(chapterId or "")
    ret:putParam("chapterId", CCString:create(ret.m_chapterId))
    return ret
end

-- 处理章节奖励回包，并把完整章节进度转交给管理器完成弹奖励和状态落地。
function ChapterTasksGetChapterRewardCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")

    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then
        return tbl
    end

    local mgr = require("game.ChapterTasks.ChapterTasksMgr").getInstance()
    mgr:handleChapterRewardSuccess(tbl)
    return true
end

return ChapterTasksGetChapterRewardCommand
