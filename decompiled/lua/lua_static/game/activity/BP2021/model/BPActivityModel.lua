-- @Author: yanwei
-- @Date: 2021-12-17 11:17:31
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-17 11:17:31
-- BPserverdata
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local BPActivityModel = class('BPActivityModel', BaseModel)

function BPActivityModel:init(  )
	self.control = BPActivityController:getInstance()
    self.m_actData = {}
end

function BPActivityModel:getActivityId()
    return self.control:getActivityId()
end

function BPActivityModel:parse( tbl )
	self.super.parse(self, tbl)
end

function BPActivityModel:isLoadData()
    -- 是否加载数据
    return not not self.m_actData[self:getActivityId()]
end

function BPActivityModel:setTaskConfig(activityId, taskObj)
    -- 设置taskConfig
    local configModel = self.control:getConfigModel()
    local taskId = taskObj.taskId
    local config = configModel:getBPTaskConfigById(activityId, taskId)
    taskObj.taskConfig = config
end

function BPActivityModel:mergeObj(old, new)
    -- 合并数据
    if not old or not new then
        return
    end
    for k,v in pairs(new) do
        old[k] = v
    end
end

function BPActivityModel:mergeTasks(activityId, tasks)
    -- 合并任务数据
    local actData = self:getActivityData(activityId)
    local originTasks = actData.tasks
    local temp = {}
    for k,v in pairs(originTasks) do
        temp[v.taskId] = k
    end
    for k,v in pairs(tasks) do
        local idx = temp[v.taskId]
        self:setTaskConfig(activityId, v)
        if idx then
            -- originTasks[idx] = v
            self:mergeObj(originTasks[idx], v)
        else
            table.insert(originTasks, v)
        end
    end
end

function BPActivityModel:dealReward(rwd)
    -- 处理奖励
    createTableFlyReward(rwd)
end

function BPActivityModel:parseTaskData(tbl)
    -- 主界面数据
    self.m_actData[tbl.activityId] = tbl
    for k,v in pairs(tbl.tasks) do
        self:setTaskConfig(tbl.activityId, v)
    end
end

function BPActivityModel:parseTaskReceive(tbl)
    -- 领取单个个奖励
    local activityId = tbl.activityId
    self:mergeTasks(activityId, {tbl.task})
    self:dealReward(tbl.rewardArray)
end

function BPActivityModel:parseTaskAllReceive(tbl)
    -- 一键领取
    local activityId = tbl.activityId
    self:mergeTasks(activityId, tbl.tasks)
    self:dealReward(tbl.rewardArray)
end

function BPActivityModel:getActivityData(activityId)
    -- 获取活动数据
    activityId = activityId or self:getActivityId()
    return self.m_actData[activityId]
end

function BPActivityModel:getActivityTasksByGroup(activityId, groupId)
    -- 获取任务列表
    groupId = tostring(groupId)
    activityId = activityId or self:getActivityId()
    local actData = self:getActivityData(activityId)
    local ret = {}
    for k,v in ipairs(actData.tasks) do
        if v.taskConfig and v.taskConfig.groupId == groupId then
            table.insert(ret, v)
        end
    end
    table.sort(ret, function (a, b)
        return a.taskId<b.taskId
    end)
    return ret
end

function BPActivityModel:getUnLockInfoByGroup(activityId, groupId)
    -- 获取奖励解锁信息
    groupId = tostring(groupId)
    activityId = activityId or self:getActivityId()
    local actData = self:getActivityData(activityId)
    local chargeData = actData.groupId or {}
    chargeData = chargeData[groupId] or {}
    local chargeTbl = {}
    for i,v in ipairs(chargeData) do
        if not table.isNilOrEmpty(v) then
            for k,id in pairs(v) do
                chargeTbl[k] = id
            end
        end
    end
    local exchanges = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",activityId,"para"..groupId)
    exchanges = string.split(exchanges, ';')
    local ret = {}
    for i = 1, 2 do
        local info = {}
        info.groupId = groupId
        info.activityId = activityId
        info.id = exchanges[i]
        info.buy = not not chargeTbl[info.id]
        --exchange
        local exchange = LiBaoController.getInstance():getGoldExchangeItemById(info.id)
        info.exchange = exchange
        table.insert(ret, info)
    end
    return ret
end

function BPActivityModel:getTaskStates(taskObj, unlockInfo)
    -- 获取任务的按钮状态
    local taskConfig = taskObj.taskConfig
    local cur = tonumber(taskObj.cur)
    local total = tonumber(taskConfig.target_num)
    local status = {}
    local free = {reward = taskConfig.free_reward}
    table.insert(status, free)
    local tempRwd = {'pay_reward', 'super_pay_reward'}
    for i, v in ipairs(unlockInfo) do
        local exchange = {info = v, reward = taskConfig[tempRwd[i]]}
        table.insert(status, exchange)
    end
    -- 领奖信息
    local receive = taskObj.receives or {}
    local _receive = {}
    for i,v in ipairs(receive) do
        for k,rwdId in pairs(v) do
            _receive[k] = rwdId
        end
    end

    local ret = {}
    for i,v in ipairs(status) do
        local state = 1 -- 1不可领取 2可领取 3已领取
        if cur>=total then
            if (not v.info) or v.info.buy then
                state = 2
                -- check 已领取
                if _receive[tostring(i-1)] then
                    state = 3
                end
            end
            -- 针对成就赐福，groupId==3，如果奖励领取过，则显示“已领取”。这个类型是一次性的
            if v.info ~=nil and v.info.groupId == "3" and _receive[tostring(i-1)] then
                state = 3
            end
        end
        table.insert(ret, state)
    end
    return ret
end

return BPActivityModel