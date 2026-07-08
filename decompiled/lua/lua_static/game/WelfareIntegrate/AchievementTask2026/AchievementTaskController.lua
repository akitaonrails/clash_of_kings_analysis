local AchievementTaskController = class("AchievementTaskController")
local _instance = nil
function AchievementTaskController.getInstance()
	if _instance == nil then
		_instance = AchievementTaskController.new()
	end
	return _instance
end

function AchievementTaskController:purge()
    _instance = nil
end

function AchievementTaskController:ctor()
    self.activityId = "57764"
    self.recommend_array = {} -- 推荐任务
    self.finished_array = {} -- 可领取任务
    self.unfinished_array = {} -- 未完成任务
    self.achievementTaskOpen = false -- 是否为新号
    self.taskList = {} -- 总任务列表
    self.titleNameList = {} -- 章节标题名
end

-- 必须实现的函数，按钮显示
function AchievementTaskController:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("achievement_task") then 
        return false
    end
    -- 判断城堡等级
    local castle_level = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "castle_level")
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < atoi(castle_level) then
        return false
    end
    return self.achievementTaskOpen
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function AchievementTaskController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function AchievementTaskController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.AchievementTask2026.AchievementTaskView"):create(viewSize)
    return view
end

-- 必须实现的函数：名字
function AchievementTaskController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function AchievementTaskController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local icon = "AchievementTask_icon.png"
	local scale = 0.9
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function AchievementTaskController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqData(true)
        return 0
    end
    
    local count = #self.finished_array > 0 and #self.finished_array or 0
    return count
end

----------------------------cfg start------------------------------------
function AchievementTaskController:lazyInitXmlData()
	if not self.initXml then
		self:getTaskCfg()
        self:getTabCfg()
		self.initXml = true
	end
end
-- 任务配置
function AchievementTaskController:getTaskCfg()
    if not self.m_taskData then
        self.m_taskData = luaXmlController:getGroupByKey('achievement_task')
    end
    return self.m_taskData
end
-- 页签配置
function AchievementTaskController:getTabCfg()
    if not self.m_tabData then
        self.m_tabData = luaXmlController:getGroupByKey('achievement_task_tab')
    end
    return self.m_tabData
end

function AchievementTaskController:getTabNameById(tabId)
    self:getTabCfg()
    for key, value in pairs(self.m_tabData) do
        if value.tab_id == tabId then
            return value.tab_name
        end
    end
    return ""
end

function AchievementTaskController:getTaskCfgById(id)
    self:getTaskCfg()
    return self.m_taskData[id]
end
----------------------------cfg end------------------------------------

-- 请求活动数据
function AchievementTaskController:reqData()
    utils.requestServer("achievementTask.data", nil, nil, function(tbl)
        self:parseData(tbl)
        self:setTitleNameList()
        CCSafeNotificationCenter:postNotification("MSG_AchievementTask_DATA")
        self:pushUpdateTipCountMsg(true)
    end)
end

--领取奖励
function AchievementTaskController:reqGetAward(taskId)
    local params = {{"taskId",CCString:create(taskId)}}
    utils.requestServer("achievementTask.reward.task", params, nil, function(tbl)
        if tbl.reward then
            SoundController:call("sharedSound"):call("playEffects", SoundName.push_harbor)
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.reward), true)
            -- createTableFlyReward(tbl.reward)
        end
        self:parseData(tbl.latest_data)
        self:setTitleNameList()
        CCSafeNotificationCenter:postNotification("MSG_AchievementTask_GETAWARD")
        self:pushUpdateTipCountMsg(true)
    end)
end

function AchievementTaskController:initDataArray()
    self.taskList = {}
    self.recommend_array = {}
    self.finished_array = {}
    self.finished_map = {} -- 只用作刷新红点
    self.unfinished_array = {}
    self.titleNameList = {}
end
-- 任务状态（0:未完成, 1:完成未领取, 2:已完成）
function AchievementTaskController:parseData(tbl)
    self:initDataArray()
    self.recommend_array = tbl.recommend_arr or {}
    self.finished_array = tbl.finished_arr or {}
    self.unfinished_array = tbl.unfinished_tabs or {}

    local taskList = {}
    local index = 1
    if #self.finished_array > 0 then
        for index, value in ipairs(self.finished_array) do
            self.finished_map[value.groupId] = value
        end
        table.insert(taskList, self.finished_array)
    end
    table.insert(taskList, self.recommend_array)
    for key, value in pairs(tbl.unfinished_tabs) do
        local data = tbl.unfinished_tabs[tostring(index)]
        table.sort(data, function (a, b)
            if a.state == "2" then
                a.groupId = atoi(a.groupId) + 10000
            end
            if b.state == "2" then
                b.groupId = atoi(b.groupId) + 10000
            end
            return atoi(a.groupId) < atoi(b.groupId)
        end)
        table.insert(taskList, data)
        index = index + 1
    end
    self.taskList = taskList
end

function AchievementTaskController:setTitleNameList()
    local titleText = {"53142874"} -- 推荐任务
    local count = #self.taskList - 1
    if #self.finished_array > 0 then
        titleText = {"53142873","53142874"}
        count = #self.taskList - 2 -- 已完成任务和推荐任务
    end
    for i = 1, count do
        local title = self:getTabNameById(tostring(i))
        table.insert(titleText, title)
    end
    self.titleNameList = titleText
end

function AchievementTaskController:updateTaskByData(data, updMain)
    if not self:checkOpen() then return end
    if not data or not data.taskId then
        return
    end
    if updMain and data.state == "1" then
        if self.finished_map[data.groupId] then
            return -- 如果存在同组任务就不计入
        end
        self.finished_map[data.groupId] = data
        table.insert(self.finished_array, data)
        self.taskList[2] = {}
        self.taskList[2] = self.finished_array
        CCSafeNotificationCenter:postNotification("MSG_AchievementTask_GETAWARD")
        self:pushUpdateTipCountMsg(true)
    end
end

function AchievementTaskController:getTaskList()
    return self.taskList
end

function AchievementTaskController:getTitleNameList()
    return self.titleNameList
end

function AchievementTaskController:getRecommendList()
    return self.recommend_array
end

function AchievementTaskController:getFinishedList()
    return self.finished_array
end

function AchievementTaskController:getUnfinishedList()
    return self.unfinished_array
end

function AchievementTaskController:setActOpenStatus(status)
    local isOpen = status == "1" and true or false
    self.achievementTaskOpen = isOpen
end

function AchievementTaskController:getActOpenStatus()
    return self.achievementTaskOpen
end

function AchievementTaskController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local playerUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local key = "MONSTERHUNTING_RED_SAVE_"..playerUid.."_"..startTime
    return key
end

function AchievementTaskController:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function AchievementTaskController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function AchievementTaskController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("achievement_task"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

return AchievementTaskController
