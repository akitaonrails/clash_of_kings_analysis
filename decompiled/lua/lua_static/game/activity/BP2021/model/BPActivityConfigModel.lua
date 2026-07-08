-- @Author: yanwei
-- @Date: 2021-12-17 11:30:19
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-17 11:30:19
-- BP local config
local BPActivityConfigModel = class('BPActivityConfigModel')
local ActivityConfig = {
    -- 装备BP
    ['57653'] = {
        activityId = '57653',
        task_config = 'activity_equip_bp_task',--任务表
        isopen = 'activity_equip_bp', --开关
        mainView = 'game.activity.BP2021.view.BPMainView', -- 主界面
        --消息
        net_task_data = 'equip_bp_task.data',
        net_task_receive = 'equip_bp_task.receive',
        net_task_allreceive = 'equip_bp_task.allreceive',
    },
    -- 龙魂BP
    ['57680'] = {
        activityId = '57680',
        task_config = 'activity_dragon_bp_task',--任务表
        isopen = 'acitivty_dragon_soul_bp', --开关
        funOpenAllReward = 'one_key_dragon_soul_bp_open', --开关一键领取
        mainView = 'game.activity.BP2021.view.BPDragonMainView', -- 主界面
        --消息
        net_task_data = 'dragon_bp_task.data',
        net_task_receive = 'dragon_bp_task.receive',
        net_task_batchFetchAward = 'dragon_bp_task.batchFetchAward',
        net_task_allreceive = 'dragon_bp_task.allreceive',
        --其他配置 策划不愿意配表，就配到了本地
        tabDialog = {
            "623071",--每日赐福,
            "623072",--本期赐福,
            "623073",--成就赐福,
        },
        desDialog = {
            "386102",--奖励
            "386103",--白银特权
            "386104",--黄金特权
        }
    },
    -- 合服狂欢任务
    ['57687'] = {
        activityId = '57687',
        task_config = 'activity_new_bp_task',--任务表
        isopen = 'combined_service_bp', --开关
     
        --消息
        net_task_data = 'new_bp.getData',
       -- net_task_receive = 'new_bp.receive',
        net_task_batchFetchAward = 'new_bp.batchFetchAward',
        desDialog = {
            "386102",--奖励
            "386103",--白银特权
            "386104",--黄金特权
        }
    },
    -- 回归BP
    ['57704'] = {
        activityId = '57704',
        task_config = 'activity_new_bp_task',--任务表
        isopen = 'regression_server_activity', --开关
        mainView = 'game.activity.BP2021.view.BackServerBPView', -- 主界面
        --消息
        net_task_data = 'new_bp.getData',
        -- net_task_receive = 'new_bp.receive', --回归礼物领取
        net_task_batchFetchAward = 'new_bp.batchFetchAward',
        desDialog = {
            "167549",
            "624811",
            "624812"
        }
    },
}

function BPActivityConfigModel:ctor()
    -- body
    self.bp_task_config = {}

end

function BPActivityConfigModel:getBaseConfig(activityId)
    -- 取活动的基础配置
    return ActivityConfig[activityId]
end

function BPActivityConfigModel:initBPTaskConfig(activityId)
    -- 初始化任务配置
    activityId = activityId or BPActivityController:getInstance():getActivityId()
    if self.bp_task_config[activityId] then
        return self.bp_task_config[activityId]
    end
    local temp = {}
    self.bp_task_config[activityId] = temp
    local task_config = self:getBaseConfig(activityId).task_config
    local xmlData = CCCommonUtilsForLua:getGroupByKey(task_config)
    for k,v in pairs(xmlData) do
        temp[v.id] = v
    end
    return temp
end

function BPActivityConfigModel:getBPTaskConfigById(activityId, id)
    local config = self:initBPTaskConfig(activityId)
    return config[id]
end

return BPActivityConfigModel
