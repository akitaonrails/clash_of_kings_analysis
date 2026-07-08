--[[
    EpochInfo
    纪元数据
]]

local EpochInfo = class("EpochInfo")

function EpochInfo:ctor(params)
    if params then
        self.m_epochId    = params.id          -- 纪元id
        self.m_epochOrder = atoi(params.index) -- 纪元顺序
        self.m_epochName  = params.name        -- 纪元名
        self.m_epochDesc  = params.desc        -- 纪元描述
        self.m_rewardId   = params.reward      -- 纪元奖励
        self.m_epochImage = params.image and params.image..".png"  -- 纪元配图

        local rightsTitle = string.split(params.rightsTitle, "|")   -- 领主权益标题
        local rightsDesc  = string.split(params.rightsDesc, "|")    -- 领主权益描述
        local rightsIcon  = string.split(params.rightsIcon, "|")    -- 领主权益图标
        self.m_lordRights = {}
        for index, value in ipairs(rightsTitle) do
            table.insert(self.m_lordRights, {
                title = value,
                desc  = rightsDesc[index] or "",
                icon  = rightsIcon[index] or "",
            })
        end

        local taskDesc = string.split(params.taskDesc, "|")     -- 纪元进度任务描述
        -- 当前纪元进度，通过协议初始化
        self.m_taskValue  = {type = EPOCH_PROGRESS_TYPE.TASK,  desc = taskDesc[1], curValue = 0, maxValue = 0, param = ""} -- 任务进度
        self.m_scoreValue = {type = EPOCH_PROGRESS_TYPE.SCORE, desc = taskDesc[2], curValue = 0, maxValue = 0} -- 活跃进度
        self.m_timeValue  = {type = EPOCH_PROGRESS_TYPE.TIME,  desc = taskDesc[3], curValue = 0, maxValue = 0} -- 时间进度

        -- 领奖状态：0不能领奖 1可以领奖 2已领奖
        self.m_rewardStatus = EPOCH_REWARD_STATUS.CANNOT_GET
    end
end

function EpochInfo:getProgressData()
    return {
        self.m_taskValue,
        self.m_scoreValue,
        self.m_timeValue
    }
end

function EpochInfo:getTaskValue()
    return self.m_taskValue
end

function EpochInfo:getScoreValue()
    return self.m_scoreValue
end

function EpochInfo:getTimeValue()
    return self.m_timeValue
end

function EpochInfo:getEpochId()
    return self.m_epochId
end

function EpochInfo:getEpochOrder()
    return self.m_epochOrder
end

function EpochInfo:updateCityLimit(limit_level)
    self.m_epochCityLimit = atoi(limit_level)   -- 主城等级限制
end

function EpochInfo:updateTask(epochData, curEpochOrder)
    --[[
        (String) id 纪元
        (int) reward_status 领奖状态：0不能领奖 1可以领奖 2已领奖
        (long) need_task 任务上限
        (long) cur_task 任务当前完成度
        (long) need_score 需要的活跃积分
        (long) cur_score 当前已获得的活跃积分
        (int) need_days 进入下一个纪元，需要的天数
        (int) cur_days 已完成的天数
    ]]
    self:setRewardStatus(atoi(epochData.reward_status))
    self.m_taskValue.maxValue  = atoi(epochData.need_task)
    self.m_taskValue.param     = epochData.param
    self.m_scoreValue.maxValue = atoi(epochData.need_score)
    self.m_timeValue.maxValue  = atoi(epochData.need_days)

    if curEpochOrder == self.m_epochOrder then
        self.m_taskValue.curValue  = atoi(epochData.cur_task)
        self.m_scoreValue.curValue = atoi(epochData.cur_score)
        self.m_timeValue.curValue  = atoi(epochData.cur_days)
    elseif self.m_epochOrder < curEpochOrder then
        self.m_taskValue.curValue  = self.m_taskValue.maxValue
        self.m_scoreValue.curValue = self.m_scoreValue.maxValue
        self.m_timeValue.curValue  = self.m_timeValue.maxValue
    else
        self.m_taskValue.curValue  = 0
        self.m_scoreValue.curValue = 0
        self.m_timeValue.curValue  = 0
    end

    self:updateCityLimit(epochData.limit_level)
end

function EpochInfo:getLordRights()
    return self.m_lordRights
end

function EpochInfo:getRewardStatus()
    return self.m_rewardStatus or EPOCH_REWARD_STATUS.CANNOT_GET
end

function EpochInfo:setRewardStatus(status)
    self.m_rewardStatus = status
end

function EpochInfo:getEpochReward()
    return self.m_rewardId
end

function EpochInfo:getEpochName()
    return self.m_epochName
end

function EpochInfo:getEpochDesc()
    return self.m_epochDesc
end

function EpochInfo:getEpochImage()
    return self.m_epochImage
end

function EpochInfo:getEpochCityLimit()
    return self.m_epochCityLimit
end

return EpochInfo
