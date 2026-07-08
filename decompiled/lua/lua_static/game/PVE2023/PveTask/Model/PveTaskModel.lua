---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE任务 数据详情模型类
---------------------------------------------------------------------------------------------
-- 成员 : 
--      m_plotTaskData              -- 每日任务数据
--      m_seasonTaskData            -- 赛季任务数据
--      m_achievementTaskData       -- 成就任务数据
---------------------------------------------------------------------------------------------
local PveTaskModel = class("PveTaskModel")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskModel:ctor()
    self:clearData()
end
---------------------------------------------------------------------------------------------
-- clearData -- 清除缓存数据
---------------------------------------------------------------------------------------------
function PveTaskModel:clearData()
    self.m_plotTaskData = {}
    self.m_plotNpcMap = {}
    self.m_plotNpcTaskMap = {}

    self.m_seasonTaskData = {}
    self.m_seasonTaskMap = {}
    self.m_seasonKingData = {} -- 赛季国王任务

    self.m_achievementTaskData = {}
    self.m_achievementTaskMap = {}

    self.m_personalTaskData = {}
    self.m_personalTaskMap = {}

    self.m_finishGroup = {}

    self.m_localPveNpcData = {}
    self.m_localTaskStoryData = {}
    self.m_localPveNpcLvData = {}
    self.m_localPveTaskNewData = {}
    self.m_localPveTaskSeasonData = {}
    self.m_localPveTaskUrgentData = {}
    self.m_localTaskPersonalData = {}
    self.m_localPveTaskTabConfig = {}
end
---------------------------------------------------------------------------------------------
-- initLocalPveNpcData -- 获取luaxml_pve_npc配置数据
---------------------------------------------------------------------------------------------
function PveTaskModel:initLocalPveNpcData()
    if table.isNilOrEmpty(self.m_localPveNpcData) then
        local config = luaXmlController:getGroupByKey("luaxml_pve_npc")
        for _,v in pairs(config) do
            table.insert(self.m_localPveNpcData, v)
        end
        table.sort(self.m_localPveNpcData, function(a,b)
            return atoi(a.order) < atoi(b.order)
        end)
    end
    return self.m_localPveNpcData
end
---------------------------------------------------------------------------------------------
-- initLocalTaskStoryData -- 获取luaxml_pve_task_story_group配置数据
---------------------------------------------------------------------------------------------
function PveTaskModel:initLocalTaskStoryData()
    if table.isNilOrEmpty(self.m_localTaskStoryData) then
        local config = luaXmlController:getGroupByKey("luaxml_pve_task_story_group")
        for _,v in pairs(config) do
            table.insert(self.m_localTaskStoryData, v)
        end
        table.sort(self.m_localTaskStoryData, function(a,b)
            return atoi(a.order) < atoi(b.order)
        end)
    end
    return self.m_localTaskStoryData
end
---------------------------------------------------------------------------------------------
-- initLocalPveNpcLvData -- 获取luaxml_pve_npc_level配置数据
---------------------------------------------------------------------------------------------
function PveTaskModel:initLocalPveNpcLvData()
    if table.isNilOrEmpty(self.m_localPveNpcLvData) then
        local config = luaXmlController:getGroupByKey("luaxml_pve_npc_level")
        for _,v in pairs(config) do
            table.insert(self.m_localPveNpcLvData, v)
        end
        table.sort(self.m_localPveNpcLvData, function(a,b)
            return atoi(a.lv) < atoi(b.lv)
        end)
    end
    return self.m_localPveNpcLvData
end
---------------------------------------------------------------------------------------------
-- initLocalPveTaskNewData -- 获取luaxml_pve_task_new配置数据
---------------------------------------------------------------------------------------------
function PveTaskModel:initLocalPveTaskNewData()
    if table.isNilOrEmpty(self.m_localPveTaskNewData) then
        local config = luaXmlController:getGroupByKey("luaxml_pve_task_new")
        for _,v in pairs(config) do
            table.insert(self.m_localPveTaskNewData, v)
        end
    end
    return self.m_localPveTaskNewData
end
function PveTaskModel:getLocalPveTaskNewInfo(id)
    local data = self:initLocalPveTaskNewData()
    local info = {}
    for key, value in pairs(data) do
        if value.id == id then
            info = value
            break;
        end
    end
    return info
end
---------------------------------------------------------------------------------------------
-- initLocalPveSeasonTaskData -- 获取luaxml_pve_season_task赛季任务配置数据
---------------------------------------------------------------------------------------------
function PveTaskModel:initLocalPveSeasonTaskData()
    if table.isNilOrEmpty(self.m_localPveTaskSeasonData) then
        local config = luaXmlController:getGroupByKey("luaxml_pve_season_task")
        for _,v in pairs(config) do
            self.m_localPveTaskSeasonData[v.id] = v
            --table.insert(self.m_localPveTaskSeasonData, v)
        end
    end
    return self.m_localPveTaskSeasonData
end
---------------------------------------------------------------------------------------------
-- initLocalPveTaskNewData -- 获取luaxml_pve_task_new配置数据
---------------------------------------------------------------------------------------------
function PveTaskModel:initLocalPveTaskUrgentData()
    if table.isNilOrEmpty(self.m_localPveTaskUrgentData) then
        local config = luaXmlController:getGroupByKey("luaxml_pve_task_urgent")
        for _,v in pairs(config) do
            table.insert(self.m_localPveTaskUrgentData, v)
        end
    end
    return self.m_localPveTaskUrgentData
end
---------------------------------------------------------------------------------------------
-- initLocalTaskPersonalData -- 获取luaxml_pve_task_achievement_group配置数据
---------------------------------------------------------------------------------------------
function PveTaskModel:initLocalTaskPersonalData()
    if table.isNilOrEmpty(self.m_localTaskPersonalData) then
        local config = luaXmlController:getGroupByKey("luaxml_pve_task_achievement_group")
        for _,v in pairs(config) do
            table.insert(self.m_localTaskPersonalData, v)
        end
        table.sort(self.m_localTaskPersonalData, function(a,b)
            return atoi(a.order) < atoi(b.order)
        end)
    end
    return self.m_localTaskPersonalData
end
---------------------------------------------------------------------------------------------
-- setPlotData -- 设置剧情缓存数据
---------------------------------------------------------------------------------------------
function PveTaskModel:setPlotData(data)
    self.m_plotTaskData = data
    self.m_plotNpcMap = {}
    self.m_plotNpcTaskMap = {}
    for _,v in pairs(data) do
        self.m_plotNpcMap[v.npcId] = v
        for key, value in pairs(v.npcTask) do
            local xmlData = self:getLocalTaskStoryInfo(value.taskId)
            if xmlData then
                self:checkRewardIds(xmlData.reward)
             end
            self.m_plotNpcTaskMap[value.taskId] = value
        end
    end
end
---------------------------------------------------------------------------------------------
-- getPlotData -- 获取剧情缓存数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getPlotData()
    return self.m_plotTaskData
end
function PveTaskModel:getLocalTaskStoryInfo(id)
    local data = self:initLocalTaskStoryData()
    local info = {}
    for key, value in pairs(data) do
        if value.id == id then
            info = value
            break;
        end
    end
    return info
end
---------------------------------------------------------------------------------------------
-- getPlotNpcInfo -- 根据npcId 获取npc数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getPlotNpcInfo(npcId)
    for key, v in pairs(self.m_plotTaskData) do
        if v.npcId == npcId then
            return v
        end
    end
    return  nil
end
---------------------------------------------------------------------------------------------
-- getOnePlotDataWithId -- 根据TaskId获取一个npc任务数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getOnePlotDataWithId(taskId)
    return self.m_plotNpcTaskMap[taskId]
end
---------------------------------------------------------------------------------------------
-- setSeasonData -- 设置赛季缓存数据
---------------------------------------------------------------------------------------------
function PveTaskModel:setSeasonData(data)
    self.m_seasonTaskData = data.taskArray
    self.m_seasonKingData = data.kingdomTaskArray 
    self.m_seasonTaskMap = {}
    self.m_seasonKingTaskMap = {}
    local xmlData = self:initLocalPveSeasonTaskData()
    for _,v in pairs( data.taskArray) do
        self.m_seasonTaskMap[v.taskId] = v
       if xmlData and xmlData[v.taskId] then
          self:checkRewardIds(xmlData[v.taskId].reward)
       end
    end
    for _,v in pairs( data.kingdomTaskArray) do
        self.m_seasonKingTaskMap[v.taskId] = v
        if xmlData and xmlData[v.taskId] then
            self:checkRewardIds(xmlData[v.taskId].reward)
         end
    end
end
---------------------------------------------------------------------------------------------
-- checkRewardIds -- 检索奖励
---------------------------------------------------------------------------------------------
function PveTaskModel:checkRewardIds(rewards)
    local rewardArr = {}
    local rwd = GlobalData:call("getCachedRewardData", rewards)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then
        table.insert(rewardArr,rewards)
    end
    if #rewardArr > 0 then
        -- registerScriptObserver(self, self.showRewards, MSG_GET_REWARD_DETAIL_BACK)
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    end
 end
---------------------------------------------------------------------------------------------
-- getSeasonData -- 获取赛季缓存数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getSeasonData()
    return self.m_seasonTaskData
end
---------------------------------------------------------------------------------------------
-- getSeasonKingData -- 获取赛季国王缓存数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getSeasonKingData()
    return self.m_seasonKingData
end
---------------------------------------------------------------------------------------------
-- getSeasonDataWithId -- 根据TaskId获取一个赛季任务
---------------------------------------------------------------------------------------------
function PveTaskModel:getSeasonDataWithId(taskId)
    return self.m_seasonTaskMap[taskId]
end
---------------------------------------------------------------------------------------------
-- getSeasonKingDataWithId -- 根据TaskId获取一个赛季任务
---------------------------------------------------------------------------------------------
function PveTaskModel:getSeasonKingDataWithId(taskId)
    return self.m_seasonKingTaskMap[taskId]
end
---------------------------------------------------------------------------------------------
-- setAchievementData -- 设置成就任务数据
---------------------------------------------------------------------------------------------
function PveTaskModel:setAchievementData(data)
    self.m_achievementTaskData = data
    self.m_achievementTaskMap = {}
    for _,v in ipairs(data) do
            local xmlData = self:getLocalPveTaskNewInfo(v.taskId)
            if xmlData then
                self:checkRewardIds(xmlData.reward)
             end
        self.m_achievementTaskMap[v.taskId] = v
    end
end
---------------------------------------------------------------------------------------------
-- getAchievementData -- 获取成就任务数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getAchievementData()
    return self.m_achievementTaskData
end
---------------------------------------------------------------------------------------------
-- getOneAchievementDataWithId -- 根据TaskId获取一个成就任务
---------------------------------------------------------------------------------------------
function PveTaskModel:getOneAchievementDataWithId(taskId)
    return self.m_achievementTaskMap[taskId]
end
---------------------------------------------------------------------------------------------
-- setPersonalData -- 设置个人成就任务数据
---------------------------------------------------------------------------------------------
function PveTaskModel:setPersonalData(data)
    self.m_personalTaskData = data
    self.m_personalTaskMap = {}
    for _,v in ipairs(data) do
        for key, value in pairs(v.task) do
            self.m_personalTaskMap[value.taskId] = value
        end
    end
end
---------------------------------------------------------------------------------------------
-- getLocalTaskPersonalInfo -- 获取个人成就任务数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getLocalTaskPersonalInfo(id)
    local data = self:initLocalTaskPersonalData()
    local info = {}
    for key, value in pairs(data) do
        if value.id == id then
            info = value
            break;
        end
    end
    return info
end

---------------------------------------------------------------------------------------------
-- getPersonalData -- 获取个人成就任务数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getPersonalData()
    return self.m_personalTaskData
end
---------------------------------------------------------------------------------------------
-- getOnePersonalDataWithId -- 根据TaskId获取一个个人成就任务
---------------------------------------------------------------------------------------------
function PveTaskModel:getOnePersonalDataWithId(taskId)
    return self.m_personalTaskMap[taskId]
end
---------------------------------------------------------------------------------------------
-- setFinishGroup -- 设置任务红点数据
---------------------------------------------------------------------------------------------
function PveTaskModel:setFinishGroup(data)
    self.m_finishGroup = data
end
---------------------------------------------------------------------------------------------
-- getFinishGroup -- 获取任务红点数据
---------------------------------------------------------------------------------------------
function PveTaskModel:getFinishGroup()
    return self.m_finishGroup
end
---------------------------------------------------------------------------------------------
-- initPveTaskTab -- 初始化任务Tab配置数据
---------------------------------------------------------------------------------------------
function PveTaskModel:initPveTaskTab()
    if table.isNilOrEmpty(self.m_localPveTaskTabConfig) then
        local ctrl =  require("game.PVE2023.PVEMapCtl").getInstance()
        local pveConfig = ctrl:getPVEConfig()
        local taskTabConfig = pveConfig:getSettingConfig("task_tab")
        local k1_tbl = string.split(taskTabConfig.k1,"|")
        for key, v in pairs(k1_tbl) do
            local config = string.split(v,",")
            local group = {
                type = config[1],
                name = config[2],
                cokShow = config[3],--    - 是否展示：1-展示，0-不展示
                pveShow = config[4],--    - 是否展示：1-展示，0-不展示
                cokDes = config[5],
                pveDes = config[6],
                cokGet = 0, --    - 是否可领取：1-可领取，0-不可领取
                pveGet = 0  --    - 是否可领取：1-可领取，0-不可领取
            }
            table.insert(self.m_localPveTaskTabConfig,group)
        end 
        local k1_tb2 = string.split(taskTabConfig.k2,"|")
        for key, v in pairs(k1_tb2) do
            local config = string.split(v,",")
            for i = 1, #self.m_localPveTaskTabConfig, 1 do
                if self.m_localPveTaskTabConfig[i].type == config[1] then
                    self.m_localPveTaskTabConfig[i].cokGet = config[2]
                    self.m_localPveTaskTabConfig[i].pveGet = config[3]
                end
            end
        end 
    end
    return self.m_localPveTaskTabConfig
end

return PveTaskModel