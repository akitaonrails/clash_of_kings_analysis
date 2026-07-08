-- 周年庆本期活动Ctl
local CurrentTaskController = class("CurrentTaskController")
local _instance = nil
function CurrentTaskController.getInstance()
	if _instance == nil then
		_instance = CurrentTaskController.new()
	end
	return _instance
end

function CurrentTaskController:ctor()
	self.activityId = "57740"
    self.m_data = {}
    self.m_taskMap = {}
    self.m_tasks = {} -- 任务
    self.m_rewards = {} -- 宝箱
    self.m_stageList = {}
    self.m_state = -1
    self.m_endTime = 0
    self.m_points = 0
    self.m_redDotCountBox = 0
    self.m_redDotCountTask = 0
    self.m_taskRedDotCounts = {}
end

-- 必须实现的函数，按钮显示
function CurrentTaskController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("festival_missioncontrol_b") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function CurrentTaskController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function CurrentTaskController:createView(viewSize)
    local view = Drequire("game.anniversary11.CurrentTask.CurrentTaskView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function CurrentTaskController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function CurrentTaskController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NACurTask_face")
    local icon = "anni11NA_icon_57739.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function CurrentTaskController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqData(true)
    end
    local count = self.m_redDotCountTask + self.m_redDotCountBox
    if count == 0 then
        count = self:checkRedPoint() and 1 or 0
    end
    return count
end

function CurrentTaskController:getActDesc()
    local str = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "desc"))
    return str
end

function CurrentTaskController:reqData(updMain)
    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('festival_main.data', params, nil, function ( tbl )
        self:parseData(tbl,updMain)
        CCSafeNotificationCenter:postNotification("MSG_CURRENTTASK_DATA")
    end)
end

-- 领取任务奖励
function CurrentTaskController:reqGetTaskReward(taskId)
    local params = {{"activityId",CCString:create(self.activityId)},{"taskId",CCString:create(taskId)}}
    utils.requestServer('festival_main.reward', params, nil, function ( tbl )
        if tbl.rewardArr then
            createTableFlyReward(tbl.rewardArr)
        end
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_CURRENTTASK_REWARD")
    end)
end

-- 领取宝箱奖励
function CurrentTaskController:reqGetBoxReward(stageNum)
    local params = {{"activityId",CCString:create(self.activityId)},{"stage",CCInteger:create(stageNum)}}
    utils.requestServer('festival_main.reward2', params, nil, function ( tbl )
        if tbl.rewardArr then
            createTableFlyReward(tbl.rewardArr)
        end
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_CURRENTTASK_BOXREWARD")
    end)
end

function CurrentTaskController:reqSupplyReward()
    utils.requestServer('festival_main.reward3', 
        {{"activityId", CCString:create(self.activityId)}}, nil, function ( tbl, params )
        if not table.isNilOrEmpty(tbl.rewardArr) then
            createTableFlyReward(tbl.rewardArr)
        end
        CCSafeNotificationCenter:postNotification("MSG_CURRENTTASK_SUPPLYREWARD", params)
    end )
end

----------------------------cfg start------------------------------------
function CurrentTaskController:lazyInitXmlData()
	if not self.initXml then
		self:getTaskCfg()
		self.initXml = true
	end
end

function CurrentTaskController:getTaskCfg()
    if not self.m_taskData then
        self.m_taskData = luaXmlController:getGroupByKey('luaxml_festival_daily_task')
    end
    return self.m_taskData
end

function CurrentTaskController:getTaskCfgById(id)
    self:getTaskCfg()
    return self.m_taskData[id]
end
----------------------------cfg end------------------------------------

function CurrentTaskController:parseData(tbl)
    self.m_data = tbl
    if tbl.state then
        self.m_state = tonumber(tbl.state)
    end
    if tbl.endTime then
        self.m_endTime = tbl.endTime
    end
    if tbl.points then
        self.m_points = tonumber(tbl.points)
    end
    self:updateTaskList(nil)
    if tbl.rewards then
        local count = 0
        self.m_rewards = tbl.rewards
        for i, v in ipairs(tbl.rewards) do
            if v.state == "1" then
                count = count + 1
            end
        end
        self.m_redDotCountBox = count
    end
    self:pushUpdateTipCountMsg(true)
end

function CurrentTaskController:updateTaskList(oneTaskData)
    if not self.m_taskRedDotCounts then
        self.m_taskRedDotCounts = {}
    end
    if not self.m_tasks then
        self.m_tasks = {}
    end
    if not self.m_stageList then
        self.m_stageList = {}
    end
    
    local taskRedCount = 0
    for key, value in pairs(self.m_data.tasks or {}) do
        self.m_taskMap = {}
        local taksInfo = {}
        local count = 0
        local isDone = true
        for i, v in ipairs(value.taskInfo or {}) do
            self.m_taskMap[v.taskId] = v
            if oneTaskData and oneTaskData.taskId == v.taskId then
                v.curNum = oneTaskData.curNum
                v.state = oneTaskData.state
            end
            local oneTaskCfg = self:getTaskCfgById(v.taskId)
            if oneTaskCfg and oneTaskCfg.show ~= "0" then
                v.cfg = oneTaskCfg
                table.insert(taksInfo, v)
                if v.state == "1" then
                    count = count + 1
                end
                if v.state == "0" and isDone == true then
                    isDone = false -- 是否还有未完成任务
                end
            end
        end
        self.m_taskRedDotCounts[value.stage] = count
        taskRedCount = taskRedCount + count
        self.m_tasks[atoi(value.stage)] = taksInfo
        self.m_stageList[atoi(value.stage)] = {stage=value.stage,redNum=count,isDone=isDone}
    end
    self.m_redDotCountTask = taskRedCount
end

function CurrentTaskController:updateMission(tbl)
    self:updateTaskList(tbl)
    CCSafeNotificationCenter:postNotification("MSG_CURRENTTASK_DATA")
    self:pushUpdateTipCountMsg(true)
end

-- 检查活动进行期开关
function CurrentTaskController:getActRunningOpenKey()
    return "festival_missioncontrol_sub_b"
end

function CurrentTaskController:getInfo(tbl)
    return self.m_data
end

function CurrentTaskController:getStageList()
    return self.m_stageList
end

function CurrentTaskController:getRewardsData()
    return self.m_rewards
end

function CurrentTaskController:getTasks()
    return self.m_tasks
end

function CurrentTaskController:getShowDataByStage(stageNum)
    local list = self.m_tasks and self.m_tasks[stageNum] or {}
    for index, value in ipairs(list) do
        local orderNum = atoi(value.state)
        if value.state ~= "2" then
            orderNum = value.state == "1" and 0 or 1
        end
        value.order = orderNum
    end
    table.sort(list, function(a,b)
        if a.order == b.order then
            return a.taskId < b.taskId
        else
            return a.order < b.order
        end
    end)
    return list
end

function CurrentTaskController:getGameTimeStr(state, endTime)
    local nowTime = GlobalData:call("getWorldTime")
    local str = "" -- 活动倒计时 剩余查看时间
    if state <= ANNI11_ACT_STATE.PREVIEW_REWARD then -- 预告
        return getLang("150889",CC_SECTOA(endTime - nowTime))
	end
    if state == ANNI11_ACT_STATE.SHOW then -- 结算中
        return getLang("52666044")..CC_SECTOA(endTime - nowTime)
    end
    if state == ANNI11_ACT_STATE.RUNNING then -- 进行中
        return getLang("671104")..CC_SECTOA(endTime - nowTime)
    end
    return str
end

function CurrentTaskController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
     local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "ANNI_CURRENTTASK_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

function CurrentTaskController:saveRedPoint()
    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function CurrentTaskController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function CurrentTaskController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

return CurrentTaskController