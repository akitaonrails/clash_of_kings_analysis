-- @Author: yanwei
-- @Date: 2021-12-17 11:03:22
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-17 11:03:22
-- 活动BP的controller
local BPActivityController = class('BPActivityController')

local _instanceObj = nil
function BPActivityController:getInstance()
    if not _instanceObj then
        _instanceObj = BPActivityController.new()
        guiCommonGlobal.controllerAutoPurge(_instanceObj)
        _instanceObj:init()
    end
    return _instanceObj
end

function BPActivityController:purge()
    _instanceObj = nil
end

function BPActivityController:ctor()
    self.m_activityId = nil --当前活动
end

function BPActivityController:init()
    local BPModel = require('game.activity.BP2021.model.BPActivityModel')
    local BPConfigModel = require('game.activity.BP2021.model.BPActivityConfigModel')
    local BPCmd = require('game.activity.BP2021.model.BPActivityCmd')

    self.m_BPModel = BPModel:create()
    self.m_BPConfigModel = BPConfigModel:create()
    self.m_BPCmd = BPCmd:create()
end

function BPActivityController:getActivityId()
    -- 当前活动ID
    return self.m_activityId
end

function BPActivityController:setActivityId(activityId)
    self.m_activityId = activityId
end

function BPActivityController:getBPModel()
    -- server数据
    return self.m_BPModel
end

function BPActivityController:getConfigModel()
    -- 本地配置
    return self.m_BPConfigModel
end

function BPActivityController:getCmdManager()
    -- 消息管理
    return self.m_BPCmd
end

function BPActivityController:getBaseConfig(activityId)
    -- 活动基础配置
    activityId = activityId or self.m_activityId
    return self.m_BPConfigModel:getBaseConfig(activityId)
end

function BPActivityController:openBPView(paras, activityId)
    -- 打开主界面
    if not self:isOpen(activityId) then
        return
    end
    local baseConfig = self:getBaseConfig(activityId)
    local mainView = baseConfig.mainView
    if mainView then
        local bpMainView = Drequire(mainView):create(paras)
        PopupViewController:addPopupInView(bpMainView)
    end
end

function BPActivityController:isOpen(activityId)
    -- 开关
    local baseConfig = self:getBaseConfig(activityId)
    local open = true
    if baseConfig.isopen then
        open = isFunOpenByKey(baseConfig.isopen)
    end
    local actOpen,leftTime = ActivityController.getInstance():isActivityOpenWithTime(activityId)
    open = open and actOpen
    return open
end

-- 龙魂赐福 每日消耗 和 本期消耗 数量变更推送
function BPActivityController:pushDragonSoulCostValUpdate(data)
    if self.m_activityId == '57680' then 
        local m_actData = self:getBPModel():getActivityData()
        if m_actData ~= nil then
            m_actData.dailyNum = data.dailyNum
            m_actData.activityNum = data.activityNum
        end
    end
end

return BPActivityController