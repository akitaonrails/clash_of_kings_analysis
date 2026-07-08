--[[
    EpochController
    纪元Controller
]]

-- 领奖状态：0不能领奖 1可以领奖 2已领奖
EPOCH_REWARD_STATUS = {
    CANNOT_GET  = 0,
    CAN_GET     = 1,
    HAVE_GOTTEN = 2
}

EPOCH_PROGRESS_TYPE = {
    TASK  = 0,  -- 任务进度
    SCORE = 1,  -- 活跃度进度
    TIME  = 2,  -- 时间进度
}

local _instance = nil
local EpochController = class("EpochController")
EpochController.__index = EpochController

function EpochController.getInstance()
    if not _instance then
        _instance = EpochController.new()
    end

    return _instance
end

function EpochController:purge()
	if _instance then
		_instance = nil 
	end
end

function EpochController:ctor()
    self:loadAllEpochConfig()
end

function EpochController:getEpochDataLogin()
    if CCCommonUtilsForLua:isFunOpenByKey("era_stage_setting") and not self.m_firstLogin then
        self.m_firstLogin = true
        self:sendGetEpochInfoCmd()
    end
end

function EpochController:loadAllEpochConfig()
    self.m_epochArr = {}
    self.m_epochMap = {}

    local EpochInfo = Drequire("game.Epoch.EpochInfo")
    local xmlData = CCCommonUtilsForLua:getGroupByKey("era_stage_setting")
    for _, xmlInfo in pairs(xmlData) do 
        local epochInfo = EpochInfo.new(xmlInfo)
        if epochInfo then
            table.insert(self.m_epochArr, epochInfo)

            local epochId = epochInfo:getEpochId()
            if epochId then
                self.m_epochMap[epochId] = epochInfo
            end
        end
    end

    table.sort(self.m_epochArr, function (a, b)
        return a:getEpochOrder() < b:getEpochOrder()
    end)
end

function EpochController:sendGetEpochInfoCmd()
    Drequire("game.Epoch.EpochInfoCommand").create():send()
end

function EpochController:sendGetEpochRewardCmd(epochId)
    Drequire("game.Epoch.EpochGetRewardCommand").create(epochId):send()
end

function EpochController:updateAllEpochInfo(params)
    --[[
        纪元信息命令: era.data
            params:
                无
            return:
                (String) cur_id 当前纪元id
                ISFSArray list 纪元列表
                    ISFSObject
                        (String) id 纪元
                        (int) reward_status 领奖状态：0不能领奖 1可以领奖 2已领奖
                        (long) need_task 任务上限
                        (long) cur_task 任务当前完成度
                        (long) need_score 需要的活跃积分
                        (long) cur_score 当前已获得的活跃积分
                        (int) need_days 进入下一个纪元，需要的天数
                        (int) cur_days 已完成的天数
    ]]
    self.m_curEpochId = params.cur_id
    local curEpoch = self:getEpoch(self.m_curEpochId)
    for _, epochData in ipairs(params.list or {}) do
        if self.m_epochMap[epochData.id] then
            self.m_epochMap[epochData.id]:updateTask(epochData, curEpoch:getEpochOrder())
        end
    end

    CCSafeNotificationCenter:postNotification("EpochInfoView:refreshView")
end

function EpochController:getAllEpoch()
    return self.m_epochArr or {}
end

function EpochController:updateEpochRewardStatus(epochId)
    if self.m_epochMap[epochId] then
        self.m_epochMap[epochId]:setRewardStatus(EPOCH_REWARD_STATUS.HAVE_GOTTEN)
        CCSafeNotificationCenter:postNotification("EpochInfoView:refreshReward")
    end
end

function EpochController:getEpoch(epochId)
    if epochId and self.m_epochMap[epochId] then
        return self.m_epochMap[epochId]
    end
end

function EpochController:getCurEpoch()
    return self:getEpoch(self.m_curEpochId)
end

function EpochController:isCurrentEpoch(epochId)
    return self.m_curEpochId == epochId
end

function EpochController:isEpochArrived(epochId)
    local curEpoch = self:getEpoch(self.m_curEpochId)
    local targetEpoch = self:getEpoch(epochId)
    if curEpoch and targetEpoch then
        return targetEpoch:getEpochOrder() <= curEpoch:getEpochOrder()
    else
        return false
    end
end

function EpochController:getNextEpoch()
    local curEpoch = self:getCurEpoch()
    local allEpoch = self:getAllEpoch()
    local curOrder = curEpoch:getEpochOrder() + 1
    for index, epoch in ipairs(allEpoch) do
        if epoch:getEpochOrder() > curOrder then
            return epoch
        end
    end
end

function EpochController:getLastEpoch()
    if #self.m_epochArr > 0 then
        return self.m_epochArr[#self.m_epochArr]
    end
end

function EpochController:getEpochLimit(dict)
    -- 主城等级
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv == 30 then
        mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    end

    -- 当前解锁的阶段
    local curEpoch = self:getCurEpoch()
    if curEpoch then
        if mainCityLv < curEpoch:getEpochCityLimit() then -- 达到解锁条件
            dict:setObject(CCString:create("true"), "isUnlock")
        else
            dict:setObject(CCString:create("false"), "isUnlock")
            dict:setObject(CCString:create(getLang("52145741")), "desc") -- 52145741=建筑等级已达当前纪元上限
        end
    else
        -- 没有配置表
        dict:setObject(CCString:create("true"), "noData")
    end
end

return EpochController
