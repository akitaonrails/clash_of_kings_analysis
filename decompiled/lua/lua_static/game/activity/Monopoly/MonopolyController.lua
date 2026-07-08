-- @Author: yanwei
-- @Date: 2022-06-27 09:54:24
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-27 09:54:24
-- 新的大富翁管理类
local MonopolyController = class('MonopolyController')
local SKIP_ANIM_SAVE_KEY = 'monopoly_skip_anim'

local instance = nil

function MonopolyController:getInstance()
    if not instance then
        instance = MonopolyController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
    end
    return instance
end

function MonopolyController:purge()
    instance = nil
end

function MonopolyController:ctor()
    self.m_activityId = '57664'
    self.m_activity_panel = nil
    self.m_checkSkip = nil
    self.m_curData = nil --服务端数据
    self.m_roundObjs = nil --dice数据
    self.m_loadData = false
end

function MonopolyController:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function MonopolyController:getActivityId()
    return self.m_activityId
end

function MonopolyController:initActivityPanel()
    if self.m_activity_panel then
        return self.m_activity_panel
    end
    self.m_activity_panel = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", self.m_activityId)
end

function MonopolyController:getActivityPanelByProp(propName)
    -- 取activity_panel 配置的属性
    self:initActivityPanel()
    local name = self.m_activity_panel[propName]
    return name
end

function MonopolyController:getCheckSkip()
    -- 是否跳过动画
    if self.m_checkSkip == nil then
        self.m_checkSkip = cc.UserDefault:getInstance():getIntegerForKey(SKIP_ANIM_SAVE_KEY, 0)
    end
    return self.m_checkSkip
end

function MonopolyController:setCheckSkip()
    -- 设置是否跳过动画
    local res = (self:getCheckSkip()+1)%2
    self.m_checkSkip = res
    cc.UserDefault:getInstance():setIntegerForKey(SKIP_ANIM_SAVE_KEY, res)
end

function MonopolyController:checkShowFAQ()
    local saveKey = self:getSaveKey()
    local nextCanShowTime = cc.UserDefault:getInstance():getIntegerForKey(saveKey, 0)
    local curTime = getWorldTime()
    return curTime > nextCanShowTime
end

function MonopolyController:getSaveKey()
    local saveKey = GlobalDataCtr.getUuid().."Monopoly_FAQ"
    return saveKey
end

function MonopolyController:setSaveFAQ()
    local saveKey = self:getSaveKey()
    local act = ActivityController:call("getInstance"):call("getActObj", self.m_activityId)
	if act then
		local endTime = act:getProperty("endTime")
        cc.UserDefault:getInstance():setIntegerForKey(saveKey, endTime)
	end
end

function MonopolyController:isOpen()
    local open = true
    open = open and isFunOpenByKey('monopoly_open')
    open = open and ActivityController.getInstance():isActivityOpenWithTime(self.m_activityId)
    --res
    if DynamicResourceController2:call("checkDynamicResource", "Richman_face") == false then
        DynamicResourceController2:call("bringFront", "Richman_face")
        --140218=尊敬的领主，资源正在下载中，请稍后尝试操作
        LuaController:flyHint("", "", getLang("140218"))
        open = false
    end
    return open
end

function MonopolyController:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    local view = Drequire("game.activity.Monopoly.MonopolyView"):create()
    PopupViewController:addPopupInView(view)
end

function MonopolyController:isLoadData()
    return self.m_loadData
end

function MonopolyController:getCurDataMem( dataStr )
    --取数据
    return self.m_curData and self.m_curData[dataStr] or nil
end

function MonopolyController:getRoundsObjs()
    -- 多次投掷的数据
    return self.m_roundObjs
end

function MonopolyController:getRewards( rwdId )
    local rwd = GlobalData:call("getCachedRewardData", rwdId)
	local rwdData = arrayToLuaTable(rwd)
    return rwdData
end

function MonopolyController:checkTaskCanGetRwdById( taskId )
    -- 查看任务状态
    if table.isNilOrEmpty(self.m_curData) then
        return 0
    end
    local tasks = self.m_curData.tasks or {}
    local task = tasks[taskId]
    if task.status == '0' and atoi(task.cur) >= atoi(task.target) then
        return 1
    end
    return 0
end

function MonopolyController:getTaskList()
    -- 任务列表
    local cellListData = {}
    local tasks = self.m_curData.tasks or {}
    for k,v in pairs(tasks) do
        table.insert(cellListData, v)
    end
    table.sort(cellListData, function(a, b)
        local aCanGet = self:checkTaskCanGetRwdById(a.taskId)
        local bCanGet = self:checkTaskCanGetRwdById(b.taskId)
        if aCanGet ~= bCanGet then
            return aCanGet > bCanGet
        elseif atoi(a.status) ~= atoi(b.status) then
            return atoi(a.status) < atoi(b.status)
        else
            return atoi(a.taskId) < atoi(b.taskId)
        end
    end)
    return cellListData
end

function MonopolyController:dealRound(round)
    -- 处理一轮的数据
    local roundObj = self.m_roundObjs[round]
    if table.isNilOrEmpty(roundObj) then
        assert(false, 'roundObj err')
        return
    end
    local changeBonus = false -- 变为bonus
    if self.m_curData.isBonus == '0' and roundObj.isBonus == '1' then
        changeBonus = true
    end
    self.m_curData.changeBonus = changeBonus
    roundObj.changeBonus = changeBonus
    self.m_curData.nowIndex = roundObj.nowIndex
    self.m_curData.isBonus = roundObj.isBonus
    local latticeData = roundObj.latticeData
    if not table.isNilOrEmpty(latticeData) then
        self.m_curData.latticeData = latticeData
    end
end

function MonopolyController:getRedPointNum()
    -- 红点数量
    local num = 0
    if not self.m_loadData then
        return num
    end
    local tasks = self.m_curData.tasks or {}
    for k,v in pairs(tasks) do
        local state = self:checkTaskCanGetRwdById(v.taskId)
        if state == 1 then
            num = num+1
        end
    end
    return num
end

function MonopolyController:getHighMultNum()
    -- 高倍率个数
    local heighMult = self:getActivityPanelByProp('para11')
    heighMult = tonumber(heighMult) or 0
    local latticeData = self.m_curData.latticeData
    local num = 0
    for i,v in ipairs(latticeData) do
        local multiplier = tonumber(v.multiplier)
        if multiplier>=heighMult then
            num = num+1
        end
    end
    return num
end


----------------------c2s--------------
function MonopolyController:reqData( )
    --界面数据
    utils.requestServer("monopoly.data",nil,nil,function ( tbl )
        self:parseData(tbl)
        self:getEvent(Events.MonopolyOnData):emit(tbl)
    end)
end

function MonopolyController:parseData(tbl)
    self.m_loadData = true
    self.m_curData = tbl
    local rewardIds = {}
    local tasks = tbl.tasks
    local newTasks = {}
    for i,v in ipairs(tasks) do
        table.insert(rewardIds, v.rewardId)
        newTasks[v.taskId] = v
    end
    self.m_curData.tasks = newTasks
    GlobalData:call("shared"):call("requestMultiRewardData", rewardIds)
end

function MonopolyController:reqPlayDice( count )
    --掷骰子
    utils.requestServer("monopoly.playDice",
    {{"count", CCInteger:create(count)}},nil,function ( tbl )
        self:parsePlayDice(tbl)
        self:getEvent(Events.MonopolyOnPlayDice):emit(tbl)
    end)
end

function MonopolyController:parsePlayDice(tbl)
    self.m_roundObjs = tbl.RoundObjs
end

function MonopolyController:reqTaskReward( taskId )
    --任务奖励
    utils.requestServer("monopoly.receive_task",
    {{"taskId", CCString:create(taskId)}},nil,function ( tbl )
        self:parseRewardTask(tbl)
        self:getEvent(Events.MonopolyOnReceiveTask):emit(tbl)
    end)
end

function MonopolyController:parseRewardTask(tbl)
    self.m_curData.process = tbl.process
    local task = tbl.task
    if table.isNilOrEmpty(task) then
        return
    end
    local tasks = self.m_curData.tasks or {}
    tasks[task.taskId] = task
    createTableFlyReward(tbl.rewards)
end

function MonopolyController:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    --宝箱奖励
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        utils.requestServer("monopoly.receive",
        {{"receive",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            self:parseReceive(tbl)
            self:getEvent(Events.MonopolyOnReceive):emit(tbl)
        end)
    end)
end

function MonopolyController:parseReceive(tbl)
    self.m_curData.processBoxStr = tbl.processBoxStr
    createTableFlyReward(tbl.rewards)
end

function MonopolyController:reqRefresh( )
    --刷新倍率
    utils.requestServer("monopoly.refresh",nil,nil,function ( tbl )
        self:parseRefresh(tbl)
        self:getEvent(Events.MonopolyOnRefresh):emit(tbl)
    end)
end

function MonopolyController:parseRefresh(tbl)
    self.m_curData.latticeData = tbl.latticeData
end

function MonopolyController:reqTaskData()
    -- 请求完整的任务数据
    utils.requestServer("monopoly.task_data",nil,nil,function ( tbl )
        self:parseTaskData(tbl)
        self:getEvent(Events.MonopolyOnTaskData):emit(tbl)
    end)
end

function MonopolyController:parseTaskData(tbl)
    -- body
    local tasks = tbl.tasks or {}
    local newTasks = {}
    for i,v in ipairs(tasks) do
        newTasks[v.taskId] = v
    end
    self.m_curData.tasks = newTasks
end

function MonopolyController:handlePushedMsg(tbl)
    -- 推送
    local task = tbl.task
    if table.isNilOrEmpty(task) then
        return
    end
    local tasks = self.m_curData.tasks or {}
    tasks[task.taskId] = task
    self:getEvent(Events.MonopolyPushTask):emit(tbl)
end

return MonopolyController