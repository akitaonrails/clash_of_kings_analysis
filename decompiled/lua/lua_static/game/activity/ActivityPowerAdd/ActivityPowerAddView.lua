----------------------------
-- ActivityPowerAddView
-- 战力提升活动主界面
----------------------------

local ActivityPowerAddCtl = require("game.activity.ActivityPowerAdd.ActivityPowerAddCtl")

local ActivityPowerAddView = class("ActivityPowerAddView", cc.Node)

ActivityPowerAddView.__index = ActivityPowerAddView

local MAX_BAR_WIDTH = 386 -- 对应 ccb 中进度条宽度

function ActivityPowerAddView:create(activityId, viewSize)
    local view = ActivityPowerAddView.new()
    Drequire("game.activity.ActivityPowerAdd.ActivityPowerAddView_ui"):create(view,1,viewSize)

    view.activityId = activityId
    view.viewSize = viewSize

    if view:initView() then
        return view
    end

    return nil
end

function ActivityPowerAddView:ctor()
    self.currentPower = 0
    self.maxPower = 0
    self.m_arrTaskList = {}
end

function ActivityPowerAddView:onEnter()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
    registerScriptObserver(self, self.onReceiveTaskState, "MsgActivityPowerAddGetTaskStateSucc")
    registerScriptObserver(self, self.onReceiveGetReward, "MsgActivityPowerAddGetRewardSucc")
    registerScriptObserver(self, self.refresListView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")

    ActivityPowerAddCtl.getInstance():sendCmdGetData()
end

function ActivityPowerAddView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self, "MsgActivityPowerAddGetTaskStateSucc")
    unregisterScriptObserver(self, "MsgActivityPowerAddGetRewardSucc")
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function ActivityPowerAddView:initView()
    -- 初始进度条与列表
    self:updatePowerBar()
    self.ui.m_lblTips1:setString(getLang("53152911"))
	self.ui.m_lblTips2:setString(getLang("53152913"))
    return true
end

-- 进度条：显示为 当前power/最大power，长度为百分比，并做异常保护
function ActivityPowerAddView:updatePowerBar()
    local currPower = tonumber(self.m_curPower) or 0
    local maxPower = tonumber(self.m_maxPower) or 0

    if currPower < 0 then
        currPower = 0
    end
    if maxPower < 0 then
        maxPower = 0
    end

    -- 防止除零
    local denom = maxPower > 0 and maxPower or 1
    local percent = currPower / denom
    if percent < 0 then
        percent = 0
    elseif percent > 1 then
        percent = 1
    end

    if self.ui and self.ui.m_lblProgress then
        local curStr = CC_CMDITOA(currPower)
        local maxStr = CC_CMDITOA(maxPower)
        self.ui.m_lblProgress:setString(string.format("%s/%s", curStr, maxStr))
    end

    if self.ui and self.ui.m_spr9Bar then
        self.ui.m_spr9Bar:setScaleX(percent)
    end
end

function ActivityPowerAddView:refreshPower()
    --更新进度条
    self:updatePowerBar()

    --更新战力任务列表
    self:refreshSortedTaskList()
end

-- 排序规则：
-- 1. 可领取(state == 1) 的在最上
-- 2. 未达成(state == 0)
-- 3. 已领取(state == 2) 在最下
-- 同一状态内按 power 从小到大
function ActivityPowerAddView:refreshSortedTaskList()
    if not self.m_arrTaskList then
        self.m_arrTaskList = {}
    end

    local canGet, notReached, finished = {}, {}, {}
    for _, v in ipairs(self.m_arrTaskList) do
        local state = tonumber(v.state) or ActivityPowerAddTaskState.TASK_STATE_NOT
        if state == ActivityPowerAddTaskState.TASK_STATE_ENABLE then
            table.insert(canGet, v)
        elseif state == ActivityPowerAddTaskState.TASK_STATE_FINISH then
            table.insert(finished, v)
        else
            table.insert(notReached, v)
        end
        v.curPower = self.m_curPower
    end

    local function sortByCfgPower(a, b)
        local ap = tonumber(a.power) or 0
        local bp = tonumber(b.power) or 0
        return ap < bp
    end

    table.sort(canGet, sortByCfgPower)
    table.sort(notReached, sortByCfgPower)
    table.sort(finished, sortByCfgPower)

    local result = {}
    for _, v in ipairs(canGet) do
        table.insert(result, v)
    end
    for _, v in ipairs(notReached) do
        table.insert(result, v)
    end
    for _, v in ipairs(finished) do
        table.insert(result, v)
    end

    self.m_arrTaskList = result

    for idx, v in ipairs(self.m_arrTaskList) do
        v.idx = idx
        v.parent = self.ui and self.ui.m_tableView or nil
    end

    if self.ui then
        self.ui:setTableViewDataSource("m_tableView", self.m_arrTaskList)
    end
end

function ActivityPowerAddView:refresListView()
    if self.ui then
        self.ui:setTableViewDataSource("m_tableView", self.m_arrTaskList)
    end
end

-- 接收服务器任务状态数据
function ActivityPowerAddView:onReceiveTaskState(dict)
    if not dict then
        return
    end

    local data = dictToLuaTable(dict)
    if type(data) ~= "table" then
        return
    end
    self.m_data = data

    self.m_curPower = self.m_data.curPower
    self.m_maxPower = self.m_data.maxPower
    self.m_arrTaskList = self.m_data.datas

    local rewardArr = {}
    for idx, v in ipairs(self.m_arrTaskList) do
        local rwd = GlobalData:call("getCachedRewardData", v.rewardId)
        if not rwd then
            table.insert(rewardArr, v.rewardId)
        end
    end

    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    end

    self:refreshPower()
end

-- 接收领取奖励成功
function ActivityPowerAddView:onReceiveGetReward(dict)
    if not dict then
        return
    end

    local data = dictToLuaTable(dict)
    if type(data) ~= "table" then
        return
    end

    for _, v in ipairs(self.m_arrTaskList or {}) do
        if v.index == data.index then
            v.state = ActivityPowerAddTaskState.TASK_STATE_FINISH
            break
        end
    end

    self:refreshSortedTaskList()
end

-- 点击规则按钮
function ActivityPowerAddView:onBtnRuleClick()
    local params = {}
    params.title = getLang("140072")
    params.info = getLang("53152918")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 更新时间
function ActivityPowerAddView:updateTime()
    local _stamp = getTimeStamp()
    local leftTime = ActivityPowerAddCtl.getInstance().endTime - _stamp
    if leftTime > 0 then --不在个人的活动时间不显示
        self.ui.m_lblTime:setString(format_time(leftTime))
    else
        if self.v_scheduleId then
			self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		end
    end
end

return ActivityPowerAddView

