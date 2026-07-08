---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE任务 查询类  
---------------------------------------------------------------------------------------------
local PveTaskQuery = class("PveTaskQuery")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskQuery:ctor()
    self.pveTaskMgr = PveTaskMgr.getInstance()
    self.model = self.pveTaskMgr:getTaskListModel()
end
---------------------------------------------------------------------------------------------
-- getPlotData -- 获取当前缓存中剧情任务详情数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getPlotData()
    local data = self.pveTaskMgr:getTaskListModel():getPlotData()
    return data
end
---------------------------------------------------------------------------------------------
-- getSeasonData -- 获取当前缓存中赛季任务详情数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getSeasonData()
    local data = self.pveTaskMgr:getTaskListModel():getSeasonData()
    return self.pveTaskMgr:getTaskCommod():mergeAndSortRankData(data)
end
---------------------------------------------------------------------------------------------
-- getSeasonKingData -- 获取当前缓存中赛季任务详情数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getSeasonKingData()
    local data = self.pveTaskMgr:getTaskListModel():getSeasonKingData()
    return self.pveTaskMgr:getTaskCommod():mergeAndSortRankData(data)
end
---------------------------------------------------------------------------------------------
-- getAchievementData -- 获取当前缓存中个人任务详情数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getAchievementData()
    local data = self.pveTaskMgr:getTaskListModel():getAchievementData()
    return self.pveTaskMgr:getTaskCommod():mergeAndSortRankData(data)
end

---------------------------------------------------------------------------------------------
-- getPersonalData -- 获取当前缓存中个人成就任务详情数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getPersonalData()
    local data = self.pveTaskMgr:getTaskListModel():getPersonalData()
    return data
end

function PveTaskQuery:getPlotNpcInfo(npcid)
    return self.pveTaskMgr:getTaskListModel():getPlotNpcInfo(npcid)
end
---------------------------------------------------------------------------------------------
-- getLocalPveNpcInfo -- 获取luaxml_pve_npc配置数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getLocalPveNpcInfo(id)
    local data = self.model:initLocalPveNpcData()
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
-- getLocalTaskStoryInfo -- 获取uaxml_pve_task_story_group配置数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getLocalTaskStoryInfo(id)
    local info = self.model:getLocalTaskStoryInfo(id)
    -- local info = {}
    -- for key, value in pairs(data) do
    --     if value.id == id then
    --         info = value
    --         break;
    --     end
    -- end
    return info
end
---------------------------------------------------------------------------------------------
-- getLocalPveNpcLvInfo -- 获取luaxml_pve_npc_level配置数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getLocalPveNpcLvInfo(groupId,level)
    local data = self.model:initLocalPveNpcLvData()
    local info = {}
    for key, value in pairs(data) do
        if groupId == value.level_group and value.lv == level then
            info = value
            break;
        end
    end
    return info
end
---------------------------------------------------------------------------------------------
-- getLocalPveTaskNewInfo -- 获取luaxml_pve_npc_level配置数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getLocalPveTaskNewInfo(id)
    local info = self.model:getLocalPveTaskNewInfo(id)
    -- local info = {}
    -- for key, value in pairs(data) do
    --     if value.id == id then
    --         info = value
    --         break;
    --     end
    -- end
    return info
end
---------------------------------------------------------------------------------------------
-- getLocalPveTaskSeasonInfo -- 通过id获取赛季任务配置数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getLocalPveTaskSeasonInfo(id)
    local data = self.model:initLocalPveSeasonTaskData()
    local info = {}
    if data then
        info = data[id]
    end
    return info
end
---------------------------------------------------------------------------------------------
-- getLocalPveTaskPersonalInfo -- 通过id获取个人成就任务配置数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getLocalPveTaskPersonalInfo(id)
    local info = self.model:getLocalTaskPersonalInfo(id)
    return info
end
--------------------------------------------------------------------------------------------
-- getPveTaskTab -- 获取任务Tab配置数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getPveTaskTab()
    local config = self.model:initPveTaskTab()
    return config
end
--------------------------------------------------------------------------------------------
-- getPveTaskTabByType -- 根据type类型获取tab配置数据
---------------------------------------------------------------------------------------------
function PveTaskQuery:getPveTaskTabByType(type)
    local info = {}
    local config = self.model:initPveTaskTab()
    for key, value in pairs(config) do
        if value.type == type then
            info = value
            break
        end
    end
    return info
end
--------------------------------------------------------------------------------------------
-- checkGetTaskRewardByType -- 根据type类型判断是否可领取任务奖励
---------------------------------------------------------------------------------------------
function PveTaskQuery:checkGetTaskRewardByType(type)
    local tbl = {
        get = true,
        des = ""
    }
    local tab = self:getPveTaskTabByType(type)
    if not tab then
        return false
    end
    if isInPve2023ServerNow() then
        tbl.get = tab.pveGet
        tbl.des = tab.pveDes or "52631070"
    else
        tbl.get = tab.cokGet
        tbl.des = tab.cokDes or "52631071"
    end
    return tbl
end
---------------------------------------------------------------------------------------------
-- checkRedDotWithType -- 查看某一组任务是否有可领取红点
---------------------------------------------------------------------------------------------
function PveTaskQuery:checkRedDotWithType(group_type)
    local data = self.model:getFinishGroup()
    local info = table.find(data, function(cur)
        return atoi(cur) == group_type
    end)
    return not not info
end
---------------------------------------------------------------------------------------------
-- checkRedDot -- 查看任务是否有可领取红点
---------------------------------------------------------------------------------------------
function PveTaskQuery:checkRedDot()
    -- local data = self.model:getFinishGroup()
    -- return not table.isNilOrEmpty(data)
    -- 根据任务是否开启判断

    local openType = {}
	local tabData = self:getPveTaskTab()
	for k, v in pairs(tabData) do
		local isShow = true
		if isInPve2023ServerNow() then
			isShow = v.pveShow
		else
			isShow = v.cokShow
		end
		if isShow == "1" then
			table.insert(openType,tonumber(v.type))
        end
    end

    for k, v in ipairs(openType) do
        if self:checkRedDotByType(v) > 0 then
           return true
        end
    end
    return false
end
-- 根据任务类型获取红点
function PveTaskQuery:checkRedDotByType(type)
    local red_count = 0
    local data = {}
    if type == PveTaskType.PVETASK_PLOT then
        data = self:getPlotData()
    elseif type == PveTaskType.PVETASK_SEASON then
        data = self:getSeasonData()
        local king =  self:getSeasonKingData()
        for key, v in pairs(king) do
            table.insert(data,v)
        end
    elseif type == PveTaskType.PVETASK_URGENT then
        data = self:getAchievementData()
    elseif type == PveTaskType.PVETASK_PERSONAL then
        data = self:getPersonalData()
    end
    for key, v in pairs(data) do
        if type == PveTaskType.PVETASK_PLOT then
            for key, value in pairs(v.npcTask) do
                if value.state == '1' then
                    red_count = red_count + 1
                end
            end
        elseif type == PveTaskType.PVETASK_PERSONAL then
            for key, value in ipairs(v.task) do

                local taskStateNum = 0
                for _, tmp in ipairs(value.taskList) do
                    local state = tmp.state
                    if state == "1" then
                        taskStateNum = taskStateNum + 1
                    end
                end
                if value.state == '1' or (value.state == "0" and taskStateNum >= #value.taskList) then
                    red_count = red_count + 1
                end
            end
        else
            if v.state == '1' then
                red_count = red_count + 1
            end
        end
    end
    return red_count
end
return PveTaskQuery