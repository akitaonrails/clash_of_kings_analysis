-- @Author: yanwei
-- @Date: 2021-06-02 15:22:36
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-02 15:22:36
-- 永夜城英雄领取功能
local NCHeroGetController = class('NCHeroGetController')

NCHeroGetController.ActivityId = {
    NightHero = '52245221', --永夜英雄
}

local _ncHeroControlInst = nil
function NCHeroGetController:getInstance()
    if not _ncHeroControlInst then
        _ncHeroControlInst = NCHeroGetController.new()
        guiCommonGlobal.controllerAutoPurge(_ncHeroControlInst)
    end
    return _ncHeroControlInst
end

function NCHeroGetController:ctor()
    self._data = nil
    self.m_isHasActivity = 0 -- 是否触发活动
    self.m_finishActivity = '' -- 完成activity
    
    self.m_config_active_hero = nil
end

function NCHeroGetController:purge()    
    _ncHeroControlInst = nil
end

function NCHeroGetController:initActiveHeroConfig()
    -- night_city_hero_activity
    if not self.m_config_active_hero then
        self.m_config_active_hero = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('night_city_hero_activity')
        for k,v in pairs(xmlData) do
            self.m_config_active_hero[v.id] = v
        end
    end
    return self.m_config_active_hero
end

function NCHeroGetController:getActiveHeroConfig(activityId)
    -- 根据id取配置
    self:initActiveHeroConfig()
    return self.m_config_active_hero[activityId]
end

function NCHeroGetController:getTaskConfig(taskId)
    -- 任务本地配置 night_city_hero_task
    taskId = tostring(taskId)
    return CCCommonUtilsForLua:getPropDictByIdGroup("night_city_hero_task", taskId)
end

function NCHeroGetController:parseServerData(dataConfig)
    -- 服务器数据
    -- 	isHasActivity(boolean) 是否有触发的活动
    if dataConfig then
        local item = dataConfig:objectForKey("night_hero_task")
        if item then
            local night_hero_task = dictToLuaTable(item)
            self.m_isHasActivity = tonumber(night_hero_task.isHasActivity)
            self.m_finishActivity = night_hero_task.finishActivity
            Dprint('parseServerData:NCHeroGetController--', self.m_isHasActivity, self.m_finishActivity)
		end
    end
end

function NCHeroGetController:getData()
    -- info数据
    return self._data
end

function NCHeroGetController:getActivityArray()
    if table.isNilOrEmpty(self._data) then
        return {}
    end
    return self._data.activityArray or {}
end

function NCHeroGetController:getActivityData(activityId)
    -- 活动数据
    local activityArray = self:getActivityArray()
    if string.isNilOrEmpty(activityId) then
        return activityArray[1]
    end
    for i, v in ipairs(activityArray) do
        if v.activityId == activityId then
            return v
        end
    end
end

function NCHeroGetController:checkFinished(activityId)
    -- 检查活动是否完成
    local finished = {}
    local activitys = string.split(self.m_finishActivity, ';')
    for i,v in ipairs(activitys) do
        finished[v] = true
    end
    return finished[activityId]
end

--------------消息-----------------
function NCHeroGetController:reqInfo()
    -- 列表
    local params = {}
    utils.requestServer('nightHero.info', params, nil, function ( tbl )
        self._data = tbl
        NightCityController:getInstance():trigger(NightCityEvents.NightHeroOnInfo, tbl)
	end )
end

function NCHeroGetController:reqGetReward(activityId)
    -- 领取奖励
    local params = {{"activityId", CCString:create(tostring(activityId))}}
    utils.requestServer('nightHero.getReward', params, nil, function ( tbl )
        local rewardInfo = tbl.rewardInfo -- 奖励数据
        local rwdArr = luaToArray(rewardInfo)  
        local rwdInfo = RewardController:call("retReward", rwdArr)
        
        NightCityController:getInstance():trigger(NightCityEvents.NightHeroOnGetReward, tbl)

        self.m_isHasActivity = 0
        self:tryDestroyIcon()
	end )
end

function NCHeroGetController:pushNightHeroTask(tbl)
    -- 推送
    self.m_isHasActivity = tonumber(tbl.isHasActivity)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_NIGHTCITY then
        self:tryCreateIcon()
    end
end

function NCHeroGetController:pushNightHeroTaskFinish(tbl)
    self.m_finishActivity = tbl.finishActivity
    NightCityController:getInstance():trigger(NightCityEvents.NightHeroFinishActivity, self.m_finishActivity)
end
--------------消息end-----------------

function NCHeroGetController:getIconConfig()
    return {iconName = "game.NightCity.nightHero.NightHeroIcon", iconType = 11, scene = 'night', activityId = NCHeroGetController.ActivityId.NightHero}
end
function NCHeroGetController:tryCreateIcon()
    if self.m_isHasActivity == 0 then
        return
    end
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
    -- 检查红点
    NightCityController:getInstance():trigger(NightCityEvents.NightHeroFinishActivity, self.m_finishActivity)
end

function NCHeroGetController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

return NCHeroGetController