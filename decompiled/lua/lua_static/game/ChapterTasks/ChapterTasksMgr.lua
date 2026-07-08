--[[
    ChapterTasks 管理器
    负责章节配置读取、任务列表整理、状态排序、领奖协议分发，以及界面刷新通知派发。
]]
local ChapterTasksMgr = class("ChapterTasksMgr")
local MSG_CHAPTER_TASKS_TASK_REWARD = "MSG_CHAPTER_TASKS_TASK_REWARD"
local MSG_CHAPTER_TASKS_CHAPTER_REWARD = "MSG_CHAPTER_TASKS_CHAPTER_REWARD"
local MSG_CHAPTER_TASKS_UI_UPDATE = "MSG_CHAPTER_TASKS_UI_UPDATE"
local NEW_CHAPTER_TASK_SWITCH = "X_new_chapter_task"
local TASK_STATE_LOCKED = 0
local TASK_STATE_CAN_REWARD = 1
local TASK_STATE_REWARDED = 2

local s_instance = nil

local function showReward(rewardArr)
    if not rewardArr then
        return
    end

    if type(rewardArr) == "table" then
        if not table.isNilOrEmpty(rewardArr) then
            createTableFlyReward(rewardArr)
        end
    else
        PortActController:call("flyReward", rewardArr, true)
        local rwdInfo = RewardController:call("retReward", rewardArr)
        CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
        CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
    end
end

local function sortTaskList(taskList, sortWeightFunc)
    table.sort(taskList, function(a, b)
        local aWeight = sortWeightFunc(tonumber(a.state))
        local bWeight = sortWeightFunc(tonumber(b.state))
        if aWeight ~= bWeight then
            return aWeight < bWeight
        end

        local aOrder = a.order or 0
        local bOrder = b.order or 0
        if aOrder ~= bOrder then
            return aOrder < bOrder
        end

        return tostring(a.taskId or "") < tostring(b.taskId or "")
    end)
end

-- 单例入口，章节任务相关状态统一由管理器持有。
function ChapterTasksMgr.getInstance()
    if not s_instance then
        s_instance = ChapterTasksMgr.new()
    end

    return s_instance
end

ChapterTasksMgr.TASK_STATE_LOCKED = TASK_STATE_LOCKED
ChapterTasksMgr.TASK_STATE_CAN_REWARD = TASK_STATE_CAN_REWARD
ChapterTasksMgr.TASK_STATE_REWARDED = TASK_STATE_REWARDED

function ChapterTasksMgr:isNewChapterTaskOpen()
    return CCCommonUtilsForLua:isFunOpenByKey(NEW_CHAPTER_TASK_SWITCH) and self.m_currentTasks and next(self.m_currentTasks) --如果玩家不满足开启条件或者已经完成全部章节奖励，tasks会为空数组，此时将开关设为关
end

-- C++ 侧 fireEvent 进入 Lua 的总入口，负责打开界面和同步章节任务进度。
function ChapterTasksMgr:fireEventRef(key, dict)
    if key == "open_ChapterTasksView" then
        self:openView()
    elseif key == "setTaskProgressDict" then
        self:setTaskProgressDict(dict)
    elseif key == "refreshChapterTasksUI" then
        self:notifyChapterTasksUIUpdate()
    elseif key == "requestTaskReward" then
        local taskInfo = type(dict) == "userdata" and (dictToLuaTable(dict) or {}) or (dict or {})
        self:requestTaskReward(taskInfo)
    elseif key == "requestChapterReward" then
        self:requestChapterReward()
    elseif key == "onTaskBarClickGuide" then
        -- C++ 传入 taskId，Lua 查 guide 配置；有配置则 push 引导并设 handled=1，C++ 不走 jumpToTarget
        local info = type(dict) == "userdata" and (dictToLuaTable(dict) or {}) or (dict or {})
        local taskId = tostring(info.taskId or "")
        local guideKey = self:_getGuideByTaskId(taskId)
        Dprint("[CTG] onTaskBarClickGuide taskId="..taskId.." guide="..tostring(guideKey))
        if not string.isNilOrEmpty(guideKey) then
            Dprint("[CTG] onTaskBarClickGuide -> push guide, C++ will return")
            LuaScriptGuideController:getInstance():push(guideKey)
            if type(dict) == "userdata" then
                dict:setObject(CCString:create("1"), "handled")
            end
        else
            Dprint("[CTG] onTaskBarClickGuide -> no guide, fallback to jumpToTarget")
        end
    elseif key == "isNewChapterTaskOpen" and type(dict) == "userdata" then
        dict:setObject(CCString:create(self:isNewChapterTaskOpen() and "1" or "0"), "state")
    end
end

-- 初始化配置缓存、当前章节和本地任务状态缓存。
function ChapterTasksMgr:ctor()
    self.m_chapterCfg = nil
    self.m_taskCfg = nil
    self.m_currentChapterId = nil
    self.m_currentTasks = {}
end

-- 按需加载章节配置和任务配置，避免频繁读取 xml。
function ChapterTasksMgr:ensureConfigLoaded()
    if not self.m_chapterCfg then
        self.m_chapterCfg = luaXmlController:getGroupByKey("luaxml_chapter") or {}
    end
    if not self.m_taskCfg then
        self.m_taskCfg = luaXmlController:getGroupByKey("luaxml_chapter_task") or {}
    end
end

-- 从 C++ 字典中解析 chapterId；这里保留了旧的调试写法，后续可直接切回真实解析逻辑。
function ChapterTasksMgr:getChapterIdFromDict(dict)
    if dict and dict.objectForKey then
        local chapterObj = dict:objectForKey("chapterId")
        if chapterObj then
            local chapterId = nil
            if chapterObj.getCString then
                chapterId = chapterObj:getCString()
            elseif chapterObj.intValue then
                chapterId = tostring(chapterObj:intValue())
            end
            if not string.isNilOrEmpty(chapterId) then
                return tostring(chapterId)
            end
        end
    end

    return nil
end

-- 当前章节允许为空；为空时界面走空展示，不兜底默认章节。
function ChapterTasksMgr:setCurrentChapterId(chapterId)
    if string.isNilOrEmpty(chapterId) then
        self.m_currentChapterId = nil
        self.m_currentTasks = {}
        return
    end
    self.m_currentChapterId = tostring(chapterId)
end

-- 当前章节奖励是否已领取也挂在 m_currentTasks 上，避免再维护独立缓存。
function ChapterTasksMgr:setCurrentTaskRewardReceived()
    self.m_currentTasks.rewardState = 1
end

-- 把服务端下发的 chapterId 和 tasks 写入当前章节缓存，并同步生成当前章节任务列表。
function ChapterTasksMgr:setTaskProgressDict(progressDict)
    local chapterData = type(progressDict) == "userdata" and (dictToLuaTable(progressDict) or {}) or (progressDict or {})
    local chapterId = tostring(chapterData.chapterId or "")
    if string.isNilOrEmpty(chapterId) then
        self:setCurrentChapterId(nil)
        return
    end

    self:setCurrentChapterId(chapterId)
    self:ensureConfigLoaded()

    local rawTasks = chapterData.tasks
    local taskDict = {}
    if type(rawTasks) == "userdata" then
        local taskArray = arrayToLuaTable(rawTasks) or {}
        for _, progressInfo in ipairs(taskArray) do
            local taskId = tostring(progressInfo.taskId or "")
            if string.isNilOrEmpty(taskId) == false then
                taskDict[taskId] = progressInfo
            end
        end
    elseif type(rawTasks) == "table" then
        if rawTasks[1] ~= nil then
            for _, progressInfo in ipairs(rawTasks) do
                local taskId = tostring(progressInfo.taskId or "")
                if string.isNilOrEmpty(taskId) == false then
                    taskDict[taskId] = progressInfo
                end
            end
        else
            taskDict = rawTasks
        end
    end

    local chapterCfg = self:getChapterCfg(self.m_currentChapterId)
    local currentTasks = {}
    if chapterCfg and not string.isNilOrEmpty(chapterCfg.task_group_id) then
        local taskIds = string.split(chapterCfg.task_group_id, ";")
        for idx, taskId in ipairs(taskIds or {}) do
            local taskCfg = self:getTaskCfg(taskId)
            if taskCfg then
                local progressInfo = taskDict[tostring(taskId)] or taskDict[taskId]
                if type(progressInfo) == "userdata" then
                    progressInfo = dictToLuaTable(progressInfo) or {}
                end
                progressInfo = progressInfo or {}

                local process = tonumber(progressInfo.process) or 0
                local state = tonumber(progressInfo.state) or 0
                local target = tonumber(progressInfo.target) or 0

                local taskInfo = {
                    taskId = taskId,
                    chapterId = self.m_currentChapterId,
                    chapterRewardDesc = chapterCfg.reward_desc,
                    order = tonumber(taskCfg.order) or idx,
                    target = target,
                    process = process,
                    state = state,
                    go = taskCfg.go,
                    go_type = taskCfg.go_type,
                    condition_type = taskCfg.condition_type,
                    para1 = taskCfg.para1,
                    para2 = taskCfg.para2,
                    para3 = taskCfg.para3,
                    reward = taskCfg.reward,
                    desc = taskCfg.desc,
                    guide = taskCfg.guide,
                    end_guide = taskCfg.end_guide,
                    show_num = taskCfg.show_num,
                }
                table.insert(currentTasks, taskInfo)
            end
        end
    end

    currentTasks.rewardState = chapterData.rewardState
    sortTaskList(currentTasks, function(state)
        return self:getTaskStateSortWeight(state)
    end)
    self.m_currentTasks = currentTasks
    self:notifyChapterTasksUIUpdate()
end

-- 将当前章节主界面需要展示的任务信息透传给 C++ UIComponent。
function ChapterTasksMgr:notifyChapterTasksUIUpdate()
    local notifyDict = CCDictionary:create()
    local firstUnfinishedTask = nil
    for _, taskInfo in ipairs(self.m_currentTasks or {}) do
        local state = tonumber(taskInfo.state)
        if state == TASK_STATE_LOCKED or state == TASK_STATE_CAN_REWARD then
            firstUnfinishedTask = taskInfo
            break
        end
    end

    if firstUnfinishedTask then
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.taskId or "")), "id")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.chapterId or self.m_currentChapterId or "")), "chapterId")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.order or 0)), "order")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.state or TASK_STATE_LOCKED)), "state")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.desc or "")), "desc")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.go or "")), "go")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.go_type or "")), "go_type")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.condition_type or 0)), "condition_type")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.para1 or 0)), "para1")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.para2 or 0)), "para2")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.para3 or 0)), "para3")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.target or 0)), "target")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.process or 0)), "process")
        notifyDict:setObject(CCString:create(tostring(firstUnfinishedTask.show_num or 0)), "show_num")
    elseif self:isAllTaskRewarded() then
        local chapterCfg = self:getChapterCfg(self.m_currentChapterId)
        notifyDict:setObject(CCString:create(tostring(self.m_currentChapterId or "")), "chapterId")
        notifyDict:setObject(CCString:create(tostring(chapterCfg and chapterCfg.reward_desc or "")), "chapterRewardDesc")
        notifyDict:setObject(CCString:create(tostring(TASK_STATE_REWARDED)), "state")
        notifyDict:setObject(CCString:create("1"), "allTaskRewarded")
    else
        return
    end

    CCSafeNotificationCenter:postNotification(MSG_CHAPTER_TASKS_UI_UPDATE, notifyDict)
    Dprint("[CTG] notifyChapterTasksUIUpdate -> postNotification MSG_CHAPTER_TASKS_UI_UPDATE done")
end

-- 单任务领奖成功后的刷新通知 key。
function ChapterTasksMgr:getTaskRewardNotifyKey()
    return MSG_CHAPTER_TASKS_TASK_REWARD
end

-- 章节总奖励领奖成功后的刷新通知 key。
function ChapterTasksMgr:getChapterRewardNotifyKey()
    return MSG_CHAPTER_TASKS_CHAPTER_REWARD
end

-- 章节任务进度刷新通知 key。
function ChapterTasksMgr:getUIUpdateNotifyKey()
    return MSG_CHAPTER_TASKS_UI_UPDATE
end

-- 本地更新任务状态，确保领奖成功后界面无需重新拉全量数据也能立即切态。
function ChapterTasksMgr:updateTaskState(taskId, state)
    taskId = tostring(taskId or "")
    if string.isNilOrEmpty(taskId) then
        return
    end

    for _, taskInfo in ipairs(self.m_currentTasks or {}) do
        if tostring(taskInfo.taskId or "") == taskId then
            taskInfo.state = tonumber(state) or TASK_STATE_LOCKED
            if taskInfo.state == TASK_STATE_REWARDED then
                taskInfo.process = tonumber(taskInfo.target) or tonumber(taskInfo.process) or 0
            end
            break
        end
    end
    sortTaskList(self.m_currentTasks, function(sortState)
        return self:getTaskStateSortWeight(sortState)
    end)
end

-- 服务器推送单条任务进度时，只更新当前章节缓存中的对应任务，再刷新主界面和弹窗。
function ChapterTasksMgr:updateTaskByPush(taskInfo)
    taskInfo = type(taskInfo) == "userdata" and (dictToLuaTable(taskInfo) or {}) or (taskInfo or {})
    local taskId = tostring(taskInfo.taskId or taskInfo.id or "")
    if string.isNilOrEmpty(taskId) or table.isNilOrEmpty(self.m_currentTasks) then
        return
    end

    local hasUpdated = false
    for _, currentTask in ipairs(self.m_currentTasks or {}) do
        if tostring(currentTask.taskId or "") == taskId then
            if taskInfo.process ~= nil then
                currentTask.process = tonumber(taskInfo.process) or 0
            end
            if taskInfo.state ~= nil then
                currentTask.state = tonumber(taskInfo.state) or TASK_STATE_LOCKED
            end
            if taskInfo.target ~= nil then
                currentTask.target = tonumber(taskInfo.target) or currentTask.target
            end
            hasUpdated = true
            break
        end
    end

    if not hasUpdated then
        return
    end

    sortTaskList(self.m_currentTasks, function(sortState)
        return self:getTaskStateSortWeight(sortState)
    end)
    self:notifyChapterTasksUIUpdate()
end

-- 当前打开中的章节 id。
function ChapterTasksMgr:getCurrentChapterId()
    return self.m_currentChapterId
end

-- 所有任务都进入已领奖态后，才允许显示章节总奖励按钮。
function ChapterTasksMgr:isAllTaskRewarded()
    local taskList = self:getTaskList()
    if table.isNilOrEmpty(taskList) then
        return false
    end

    for _, taskInfo in ipairs(taskList) do
        if tonumber(taskInfo.state) ~= TASK_STATE_REWARDED then
            return false
        end
    end

    return true
end

-- 拉起章节任务主界面。
function ChapterTasksMgr:openView()
    local view = Drequire("game.ChapterTasks.ChapterTasksView"):create(self.m_currentChapterId)
    if view then
        PopupViewController:addPopupView(view)
    end
end

-- 返回章节配置和实际使用的 chapterId；无章节时返回 nil, nil。
function ChapterTasksMgr:getChapterCfg(chapterId)
    self:ensureConfigLoaded()
    chapterId = chapterId or self.m_currentChapterId
    if string.isNilOrEmpty(chapterId) then
        return nil, nil
    end
    chapterId = tostring(chapterId)
    return self.m_chapterCfg[chapterId], chapterId
end

-- 读取单个任务配置。
function ChapterTasksMgr:getTaskCfg(taskId)
    self:ensureConfigLoaded()
    return self.m_taskCfg[tostring(taskId or "")]
end

-- 任务排序权重：可领奖最前，未完成其次，已领奖最后。
function ChapterTasksMgr:getTaskStateSortWeight(state)
    if state == TASK_STATE_CAN_REWARD then
        return 1
    end
    if state == TASK_STATE_LOCKED then
        return 2
    end
    if state == TASK_STATE_REWARDED then
        return 3
    end

    return 99
end

-- 组装当前章节的任务列表，并统一计算进度、状态和排序。
function ChapterTasksMgr:getTaskList()
    return self.m_currentTasks
end

-- 读取章节标题和副标题；无章节时安全返回空字符串。
function ChapterTasksMgr:getTitleAndSubtitle()
    local chapterCfg = self:getChapterCfg()
    if not chapterCfg then
        return "", ""
    end

    local order = tostring(chapterCfg.order or "1")
    local title = self:resolveLang(chapterCfg.name, string.format("Chapter %s", order))
    local subTitle = self:resolveLang("53110522", "Completion reward")
    return title, subTitle
end

-- banner 图名来自章节配置 image 字段，并在这里补上 .png。
function ChapterTasksMgr:getBannerPicName()
    local chapterCfg = self:getChapterCfg()
    if not chapterCfg or string.isNilOrEmpty(chapterCfg.image) then
        return "new_chapter_tasks_banner_1.png"
    end

    return tostring(chapterCfg.image) .. ".png"
end

-- 章节总奖励是否已领取。
function ChapterTasksMgr:isRewardReceived()
    return self.m_currentTasks and self.m_currentTasks.rewardState == 1
end

-- 只有所有任务都领完且章节奖励未领时，章节按钮才可点击。
function ChapterTasksMgr:canReceiveReward()
    return self:isAllTaskRewarded() and not self:isRewardReceived()
end

-- 发起单任务领奖协议。
function ChapterTasksMgr:requestTaskReward(taskInfo)
    if nil == taskInfo then
        return false
    end

    local taskId = taskInfo.taskId
    if string.isNilOrEmpty(taskId) then
        return false
    end

    local command = Drequire("game.ChapterTasks.ChapterTasksGetRewardCommand"):create(taskId)
    if command then
        command:send()
        return true
    end

    return false
end

-- 单任务领奖统一收口：弹通用奖励、使用服务端完整进度刷新本地状态、通知界面刷新。
function ChapterTasksMgr:handleTaskRewardSuccess(progressDict)
    local chapterData = type(progressDict) == "userdata" and (dictToLuaTable(progressDict) or {}) or (progressDict or {})
    local taskId = tostring(chapterData.taskId or "")
    Dprint("[CTG] handleTaskRewardSuccess begin taskId="..taskId)
    showReward(chapterData.rewardArr)
    -- 先读 end_guide，setTaskProgressDict 会重排任务列表导致取不到当前任务
    local endGuide = self:_getEndGuideByTaskId(taskId)
    Dprint("[CTG] handleTaskRewardSuccess end_guide="..tostring(endGuide))
    Dprint("[CTG] handleTaskRewardSuccess -> setTaskProgressDict + notifyChapterTasksUIUpdate (UI刷新)")
    self:setTaskProgressDict(progressDict)
    Dprint("[CTG] handleTaskRewardSuccess -> postNotification MSG_CHAPTER_TASKS_TASK_REWARD")
    CCSafeNotificationCenter:postNotification(MSG_CHAPTER_TASKS_TASK_REWARD, CCString:create(taskId))
    -- 领奖成功后触发 end_guide 引导（UI 已全部刷新完毕）
    if not string.isNilOrEmpty(endGuide) then
        Dprint("[CTG] handleTaskRewardSuccess -> push end_guide="..endGuide)
        LuaScriptGuideController:getInstance():push(endGuide)
    else
        Dprint("[CTG] handleTaskRewardSuccess -> no end_guide, done")
    end
end

-- 辅助：从当前任务列表取 guide
function ChapterTasksMgr:_getGuideByTaskId(taskId)
    if string.isNilOrEmpty(taskId) then return nil end
    for _, t in ipairs(self.m_currentTasks or {}) do
        if tostring(t.taskId or "") == taskId then
            return t.guide
        end
    end
    return nil
end

-- 辅助：从当前任务列表取 end_guide（应在 setTaskProgressDict 重排前调用）
function ChapterTasksMgr:_getEndGuideByTaskId(taskId)
    if string.isNilOrEmpty(taskId) then return nil end
    for _, t in ipairs(self.m_currentTasks or {}) do
        if tostring(t.taskId or "") == taskId then
            return t.end_guide
        end
    end
    return nil
end

-- 发起章节总奖励领奖协议。
function ChapterTasksMgr:requestChapterReward()
    if not self:canReceiveReward() then
        return false
    end

    local command = Drequire("game.ChapterTasks.ChapterTasksGetChapterRewardCommand"):create(self:getCurrentChapterId())
    if command then
        command:send()
        return true
    end

    return false
end

-- 章节总奖励统一收口：弹通用奖励、使用服务端完整进度刷新本地状态、通知界面关闭。
function ChapterTasksMgr:handleChapterRewardSuccess(progressDict)
    local chapterData = type(progressDict) == "userdata" and (dictToLuaTable(progressDict) or {}) or (progressDict or {})
    local chapterId = tostring(chapterData.chapterId or self.m_currentChapterId or "")
    Dprint("[CTG] handleChapterRewardSuccess begin chapterId=" .. chapterId)
    -- 先读 chapter 表 end_guide，setTaskProgressDict 可能重置缓存
    local chapterCfg = self:getChapterCfg(chapterId)
    local endGuide = chapterCfg and chapterCfg.end_guide
    Dprint("[CTG] handleChapterRewardSuccess end_guide=" .. tostring(endGuide))

    showReward(chapterData.rewardArr)
    self:setTaskProgressDict(progressDict)
    CCSafeNotificationCenter:postNotification(MSG_CHAPTER_TASKS_CHAPTER_REWARD, CCString:create(chapterId))

    if not string.isNilOrEmpty(endGuide) then
        Dprint("[CTG] handleChapterRewardSuccess -> push end_guide=" .. endGuide)
        LuaScriptGuideController:getInstance():push(endGuide)
    else
        Dprint("[CTG] handleChapterRewardSuccess -> no end_guide, done")
    end
end

-- 当前章节的奖励组 id，用于查询通用奖励配置。
function ChapterTasksMgr:getRewardId()
    local chapterCfg = self:getChapterCfg()
    return chapterCfg and tostring(chapterCfg.reward or "") or ""
end

-- 读取章节底部奖励列表，必要时触发一次奖励配置缓存加载。
function ChapterTasksMgr:getRewardList()
    local rewardId = self:getRewardId()
    if string.isNilOrEmpty(rewardId) then
        return {}
    end

    GlobalData:call("checkAndRequestRewardData", rewardId)
    local rewardArr = GlobalData:call("getCachedRewardData", rewardId)
    return rewardArr and arrayToLuaTable(rewardArr) or {}
end

-- 统一处理语言 key 和兜底文本，避免 view 层散落判断逻辑。
function ChapterTasksMgr:resolveLang(rawValue, fallback)
    if string.isNilOrEmpty(rawValue) then
        return fallback or ""
    end

    local langValue = getLang(rawValue)
    if string.isNilOrEmpty(langValue) or tostring(langValue) == tostring(rawValue) then
        return fallback or tostring(rawValue)
    end

    return langValue
end

return ChapterTasksMgr
