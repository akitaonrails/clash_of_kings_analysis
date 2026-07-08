-- 新每日任务
NewDailyActiveController2025 = class("NewDailyActiveController2025")
-- 活动道具转换
local activityRewardConfig = {
	["57753"]={	-- 领主试炼积分
		type = "7",
		itemId="36013853"
	},
    ["57771"]={	-- 建筑BP积分
		type = "7",
		itemId="36014056"
	}
}
-----------------------消息协议 start----------------------------
--请求主界面协议
local DailyActiveCmd = class("DailyActiveCmd", LuaCommandBase)
function DailyActiveCmd:create()
    local ret = DailyActiveCmd.new()
    ret:initWithName("dailyQuest2025.data")
    return ret
end

function DailyActiveCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    NewDailyActiveController2025.getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification('DAILYQEUST_INIT_2025')
    return true
end

-- 领取日奖励
local DailyQuestRewardCmd = class("DailyQuestRewardCmd", LuaCommandBase)
function DailyQuestRewardCmd:create(boxId)
    local ret = DailyQuestRewardCmd.new()
    ret:initWithName("dailyQuest2025.reward")
    ret:putParam("id", CCString:create(boxId))
    return ret
end

function DailyQuestRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "DailyQuestRewardCmd:handleReceive+++ ")
    if tbl.award then
		local rewardList = {}
		for i, v in ipairs(tbl.award) do
			if string.isNilOrEmpty(v.activityId) then
				table.insert(rewardList, v)
			else
				local config = activityRewardConfig[v.activityId]
				table.insert(rewardList, {type=config.type, value={itemId=config.itemId, rewardAdd=v.value}})
                require("game.activity.battlepass6.BattlePassControllerNew").getInstance():reqActivityDataForRedDot()-- 积分变换刷新红点
			end
		end
        if tbl.randomAward then
            for i, v in ipairs(tbl.randomAward) do
                table.insert(rewardList, v)
            end
        end
		GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardList), true)
	end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_loteryrwd)
    -- GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.award), true)
    NewDailyActiveController2025.getInstance():updateCurReward()
    NewDailyActiveController2025.getInstance():updateBoxInfo()
    return true
end

-- 领取周奖励
local AcceptWeeklyRewardCommand = class("AcceptWeeklyRewardCommand", LuaCommandBase)
function AcceptWeeklyRewardCommand:create(weeklyBoxId)
    local ret = AcceptWeeklyRewardCommand.new()
    ret:initWithName("dailyQuest2025.weekReward")
    ret:putParam("id", CCString:create(weeklyBoxId))
    return ret
end

function AcceptWeeklyRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        CCSafeNotificationCenter:call("postNotification", 'MSG_ACCEPT_WEEKLY_REWARD_FAIL_2025', params)
        return tbl
    end
    -- dump(tbl, "AcceptWeeklyRewardCommand:handleReceive+++ ")
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_loteryrwd)
	CCSafeNotificationCenter:call("postNotification", 'MSG_ACCEPT_WEEKLY_REWARD_SUCCESS_2025', params)
    return true
end

-- 快速完成单个
CompleteDailyTaskDirectly = class("CompleteDailyTaskDirectly", LuaCommandBase)
function CompleteDailyTaskDirectly:create(taskId)
    local ret = CompleteDailyTaskDirectly.new()
    ret:initWithName("dailyQuest2025.immediateTask")
    ret:putParam("id", CCString:create(tostring(taskId)))
    return ret
end

function CompleteDailyTaskDirectly:handleReceive(dict)
	local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        CCSafeNotificationCenter:call("postNotification", 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_FAIL_2025', params)
        return tbl
    end
    -- dump(tbl, "CompleteDailyTaskDirectly:handleReceive+++ ")
	CCSafeNotificationCenter:call("postNotification", 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS_2025', params)
	return true
end

-- 快速完成全部
CompleteDailyAllTaskDirectly = class("CompleteDailyAllTaskDirectly", LuaCommandBase)
function CompleteDailyAllTaskDirectly:create()
    local ret = CompleteDailyAllTaskDirectly.new()
    ret:initWithName("dailyQuest2025.immediateAllTask")
    return ret
end

function CompleteDailyAllTaskDirectly:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        CCSafeNotificationCenter:call("postNotification", 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_FAIL_2025', params)
        return tbl
    end
    -- dump(tbl, "CompleteDailyAllTaskDirectly:handleReceive+++ ")
	CCSafeNotificationCenter:call("postNotification", 'MSG_COMPLETE_DAILY_ALL_TASK_DIRECTLY_SUCCESS_2025', params)
	return true
end
-----------------------消息协议 end----------------------------

local instance = nil
function NewDailyActiveController2025.getInstance()
    if not instance then 
        instance = NewDailyActiveController2025.new() 
    end
    return instance
end

function NewDailyActiveController2025:ctor()
    self.m_hasInit = false 
    self.m_nextWeekTime = 0
    self.m_HaveDailyTaskIds = ""
    self.m_HaveWeeklyTaskIds = ""
    self.m_haveGetBoxIdMap = {}
    self.m_haveGetWeeklyBoxIdMap = {}
    self.m_itemInfo = {}
    self.m_boxInfo = {}
    self.m_weeklyBoxInfo = {}
    self.m_boxIndex = {}
    self.m_boxTipShow = {}
    self.m_quicklyItem = ""
    self.m_activePoints = 0
    self.m_weeklyActivePoints = 0
    self.m_preActPoint = 0
    self.m_tomorrowTime = 0
    self.m_hasUnlockItem = false
    self.m_curReward = 0
    self.m_perReward = 0
    self.m_lastBoxTipId = 0
    self.m_boxTipsLagTime = 0

	self.schedulerID = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false)
end

function NewDailyActiveController2025:dtor(  )
	if nil ~= self.schedulerID then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.schedulerID)
	end
end

function NewDailyActiveController2025:isOpen ()
    if not CCCommonUtilsForLua:isFunOpenByKey("new_daily_active_switch_2025") then
        return false
    end
    if not self.configData then self:lazyInitConfig() end
    return true
end

function NewDailyActiveController2025:getTipsCount ()
    local count = 0
    for _, info in pairs(self.m_boxInfo) do
        if info and info.state == BOX_COMPLETE then
            count = count + 1
        end
    end
    for _, info in pairs(self.m_weeklyBoxInfo) do
        if info and info.state == BOX_COMPLETE then
            count = count + 1
        end
    end
    return count
end

function NewDailyActiveController2025:lazyInitConfig()
    self.configData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("daily_quest_2025")
    local cloneData = luaXmlController:getCloneLuaXml(xmlData)
    for key, value in pairs(cloneData) do
        if value.show == "1" then
            if value.accept1 then
                value.unlockLevel = tonumber(value.accept1)
            end
            if value.pic then
                value.pic = value.pic..".png"
            end
            if value.icon then
                value.icon = value.icon..".png"
            end
            self.configData[value.id] = value
        end
    end
end

function NewDailyActiveController2025:reqData()
    if not self:isOpen() then
        return
    end
    local cmd = DailyActiveCmd:create()
    cmd:send()
end

function NewDailyActiveController2025:reqBoxReward(info)
    local boxId = info.id
    self.m_boxInfo[info.index].state = BOX_GET_REWARD
    self.m_haveGetBoxIdMap[boxId] = 1
    self.m_perReward = info.index

    local cmd = DailyQuestRewardCmd:create(boxId)
    cmd:send()
end

function NewDailyActiveController2025:reqWeeklyBoxReward(weeklyBoxId)
    local cmd = AcceptWeeklyRewardCommand:create(weeklyBoxId)
    cmd:send()
end

function NewDailyActiveController2025:reqCompleteDailyTaskDirectly(taskId)
    local cmd = CompleteDailyTaskDirectly:create(taskId)
    cmd:send()
end

function NewDailyActiveController2025:reqCompleteDailyAllTaskDirectly()
    local cmd = CompleteDailyAllTaskDirectly:create()
    cmd:send()
end

function NewDailyActiveController2025:resetAllData()
    self.m_tomorrowTime = self.m_tomorrowTime + 86400
    self.m_activePoints = 0
    self.m_weeklyActivePoints = 0
    self.m_preActPoint = 0
    for key, value in pairs(self.m_itemInfo) do
        if value then
            value.num = 0
            value.times = 0
        end
    end
    self.m_lastBoxTipId = 0
    self.m_curReward = 0
    self.m_boxTipsLagTime = 0
    self:updateBoxInfo()
    CCSafeNotificationCenter:postNotification('DAILYQEUST_INIT_2025')
end
-- 请求data后初始化数据
function NewDailyActiveController2025:initBackData()
    self.m_boxInfo = {}
    self.m_weeklyBoxInfo = {}
    self.m_itemInfo = {}
    self.m_boxIndex = {}
    self.m_boxTipShow = {}
    self.m_haveGetBoxIdMap = {}
    self.m_haveGetWeeklyBoxIdMap = {}
    self.m_preActPoint = 0

    self.m_lastBoxTipId = 0
    self.m_curReward = 0
    self.m_boxTipsLagTime = 0
end

function NewDailyActiveController2025:parseData(tbl)
    self:initBackData()
    -- 把宝箱领取数据放在data里
    self.m_HaveDailyTaskIds = tbl.dailyTaskId2025 or ""
    self.m_HaveWeeklyTaskIds = tbl.weekTaskRewardId2025 or ""
    if not string.isNilOrEmpty(self.m_HaveDailyTaskIds) then
        local dailyTaskIds = splitString(self.m_HaveDailyTaskIds, ";")
        for _, id in ipairs(dailyTaskIds or {}) do
            self.m_haveGetBoxIdMap[id] = 1
        end
    end
    if not string.isNilOrEmpty(self.m_HaveWeeklyTaskIds) then
        local weekTaskIds = splitString(self.m_HaveWeeklyTaskIds, ";")
        for _, id in ipairs(weekTaskIds or {}) do
            self.m_haveGetWeeklyBoxIdMap[id] = 1
        end
    end
    self.m_tomorrowTime = GlobalData:call("shared"):getProperty("tomorrow_time")
    self.m_curReward = tonumber(tbl.curReward)
    self.m_nextWeekTime = tonumber(tbl.weekEndTime)
    self.m_weeklyActivePoints = tonumber(tbl.weekTaskScore)
    for index, value in ipairs(tbl.dailyQuest or {}) do
        self:updateItemInfo(value.id,value)
    end
    self:updateActivePoint()
    for index, value in ipairs(tbl.rewardList) do
        if value.point then
            local point = tonumber(value.point)
            value.index = index
            table.insert(self.m_boxInfo, value)
            self.m_boxIndex[point] = index
            self.m_boxTipShow[point] = 0
        end
    end
    for key, value in pairs(tbl.newWeekRewardList) do
        if value.point then
            local point = tonumber(value.point)
            value.index = index
            self.m_weeklyBoxInfo[point] = value
        end
    end
    self:updateBoxInfo()
    self:updateWeeklyBoxInfo()
    self.m_hasInit = true
end

function NewDailyActiveController2025:updateItemInfo(id,tbl,setIsNew)
    local one = self:getDailyActiveCfgById(id)
    if table_is_empty(one) then 
        return
    end

    if tbl.num then
        one.num = tonumber(tbl.num)
    end
    if tbl.totalNum then
        one.totalNum = tonumber(tbl.totalNum)
    end
    one.lastTimes = atoi(one.times)
    if tbl.times then
        one.times = tonumber(tbl.times)
    end
    if tbl.totalTimes then
        one.totalTimes = tonumber(tbl.totalTimes)
    end
    local hasComplete = false
    if tbl.hasCom then
        hasComplete = tbl.hasCom
    elseif one.times >= one.totalTimes then
        hasComplete = true
        if setIsNew then
            one.isNew = true
        end
    end
    one.hasComplete = hasComplete

    if tbl.isNew ~= nil then
        one.isNew = tbl.isNew
    end
    if tbl.playAni then
        one.playAni = tbl.playAni
    end
    self.m_itemInfo[id] = one
end

function NewDailyActiveController2025:getDailyActiveCfgById(id)
    if not self.configData then self:lazyInitConfig() end
    return self.configData[id] or {}
end

function NewDailyActiveController2025:updateActivePoint()
    local activePoints = 0
    for key, value in pairs(self.m_itemInfo) do
        activePoints = activePoints + atoi(value.point) * value.times
    end
    self.m_activePoints = activePoints
    if self.m_preActPoint == 0 then
        self.m_preActPoint = activePoints
    end
end

function NewDailyActiveController2025:updateBoxInfo()
    for key, value in pairs(self.m_boxInfo) do
        local point = tonumber(value.point)
        local state = BOX_UN_COMPLETE
        if self.m_activePoints >= point then
            state = BOX_COMPLETE
        end
        if self.m_haveGetBoxIdMap[value.id] then
            state = BOX_GET_REWARD
        end
        self.m_boxInfo[key].state = state
    end
    CCSafeNotificationCenter:postNotification('DAILYQEUST_BOX_INIT_2025')
end

function NewDailyActiveController2025:updateWeeklyBoxInfo()
    for key, value in pairs(self.m_weeklyBoxInfo) do
        local point = tonumber(value.point)
        local state = BOX_UN_COMPLETE
        if self.m_weeklyActivePoints >= point then
            state = BOX_COMPLETE
        end
        if self.m_haveGetWeeklyBoxIdMap[value.id] then
            state = BOX_GET_REWARD
        end
        self.m_weeklyBoxInfo[point].state = state
    end
    CCSafeNotificationCenter:postNotification('DAILYQEUST_WEEKLY_BOX_INIT_2025')
end

function NewDailyActiveController2025:initLastBoxTipId()
    if not CCCommonUtilsForLua:call("isTestPlatformAndServer", "DailyBoxTip") then
        return
    end
    if #self.m_boxInfo == 0 then return end
    self.m_lastBoxTipId = self.m_boxInfo[1].id
    for index, value in ipairs(self.m_boxInfo) do
        if self.m_activePoints >= tonumber(value.point) then
            self.m_lastBoxTipId = value.id
            self.m_boxTipShow[value.id] = 1
        end
    end
end

function NewDailyActiveController2025:updateCurReward()
    self.m_curReward = self.m_perReward
end

function NewDailyActiveController2025:getTotalPoint()
    local total = 0
    for key, value in pairs(self.m_boxInfo) do
        if tonumber(value.point) > total then
            total = tonumber(value.point)
        end
    end
    return total
end

function NewDailyActiveController2025:setPreActPoint(point)
    self.m_preActPoint = point
end

function NewDailyActiveController2025:getHaveGetBoxNum()
    local count = 0
	for key, value in pairs(self.m_haveGetBoxIdMap) do
        if value then
            count = count + 1
        end
    end
    return count
end

function NewDailyActiveController2025:getSortItemArr()
    -- 1.刚解锁项目 2.可进行项目 3.已完成项目 4.锁住项目
    local itemArr = {}
    local unlockArr = {}
    local lockArr = {}
    local mainLevel = FunBuildController:call("getMainCityLv")
    for key, value in pairs(self.m_itemInfo) do
        value.unlock = false
        value.playAni = false
        if value.unlockLevel > mainLevel then
            value.unlock = true
            table.insert(lockArr, value)
        else
            table.insert(unlockArr, value)
        end
    end
    local comArr = {}
    local unComArr = {}
    for index, value in ipairs(unlockArr) do
        if value.hasComplete then
            table.insert(comArr, value)
        else
            table.insert(unComArr, value)
        end
    end
    local comPlayArr = {}
    local comUnplayArr = {}
    for index, value in ipairs(comArr) do
        if value.isNew then
            table.insert(comPlayArr, value)
        else
            table.insert(comUnplayArr, value)
        end
    end
    if self.m_hasUnlockItem and #comPlayArr == 0 then
        local playArr = {}
        local unPlayArr = {}
        for index, value in ipairs(unComArr) do
            if value.unlockLevel == mainLevel then
                value.playAni = true
                table.insert(playArr, value)
            else
                table.insert(unPlayArr, value)
            end
        end
        self:sortArray(playArr)
        self:sortArray(unPlayArr)
        table.append(itemArr, playArr)
        table.append(itemArr, unPlayArr)
    else
        self:sortArray(comPlayArr)
        self:sortArray(unComArr)
        table.append(itemArr, comPlayArr)
        table.append(itemArr, unComArr)
    end
    self:sortArray(comUnplayArr)
    self:sortArray(lockArr)
    table.append(itemArr, comUnplayArr)
    table.append(itemArr, lockArr)
    self.m_hasUnlockItem = false

    return itemArr
end

function NewDailyActiveController2025:getUncompletedSortItemArr()
    local unlockArr = {}
    local mainLevel = FunBuildController:call("getMainCityLv")
    for key, value in pairs(self.m_itemInfo) do
        if value.unlockLevel <= mainLevel then
            table.insert(unlockArr, value)
        end
    end
    local unComArr = {}
    for index, value in ipairs(unlockArr) do
        if not value.hasComplete then
            table.insert(unComArr, value)
        end
    end
    local itemArr = self:sortArray(unComArr)
    return itemArr
end

function NewDailyActiveController2025:sortArray(data)
    table.sort(data,function (a,b)
        local key1 = a.id
        local key2 = b.id
        if CCCommonUtilsForLua:isFunOpenByKey("daily_quest_rank") then
            return atoi(a.rank) > atoi(b.rank)
        else
            local point1 = tonumber(a.point) * tonumber(a.totalTimes)
            local point2 = tonumber(b.point) * tonumber(b.totalTimes)
            return point1 > point2
        end
    end)
    return data
end

function NewDailyActiveController2025:GetDailyTaskFinishCost(taskId)
	local curCost = 0
	local info = self.m_itemInfo[taskId]
	if info then
		local totalTimes = info.totalTimes
		local times      = info.times
		local point      = tonumber(info.point)
		local costitem   = atoi(info.costitem)
		curCost = math.ceil((totalTimes - times) * point / costitem)
	end
	return curCost
end

function NewDailyActiveController2025:goActTarget(id)
	local info = self.m_itemInfo[id]
    if not info then return end
	CCCommonUtilsForLua.jumpToTarget(info.gotype,info.go)
end

function NewDailyActiveController2025:onGetWeeklyBoxRewardSucceed(itemId,weeklyActivePoints)
    local weekInfo = self.m_weeklyBoxInfo[itemId]
	self.m_weeklyBoxInfo[itemId].state = BOX_GET_REWARD
    self.m_haveGetWeeklyBoxIdMap[weekInfo.id] = 1
    self.m_weeklyActivePoints = weeklyActivePoints
    self:updateWeeklyBoxInfo()
end

function NewDailyActiveController2025:checkItemTip(itemId)
    local mainLevel = FunBuildController:call("getMainCityLv")
    if mainLevel < 4 then 
        return false 
    end
    local info = self.m_itemInfo[itemId]
    if not info then 
        return false 
    end
    if info.times <= info.lastTimes then
        return false
    end
    local temp = splitString(info.range,";")
    for index, value in ipairs(temp or {}) do
        local posIndex = string.find(value, "%d")
        if posIndex then
            local lv = tonumber(string.sub(value, posIndex))
            if info.lastTimes < lv then
                if info.times < lv then
                    break
                else
                    local point = (info.times - info.lastTimes) * tonumber(info.point)
                    if point > 0 then
                        return true
                    end
                end
            end
        end
    end 
    return false
end

function NewDailyActiveController2025:setBoxTipsLagTime(itemId)
	if itemId == "5000002" or itemId == "5000003" or itemId == "5000012" or itemId == "5000016" then
        self.m_boxTipsLagTime = 2
    end
end

function NewDailyActiveController2025:showItemTips(itemIds)
	local count = #itemIds
    if count > 3 then
        CCCommonUtilsForLua:call("flyHint", "dailyActive_icon.png", _lang("133104"), getLang('52034818'), 3, 0, false, 0.2)
    else
        for index, itemId in ipairs(itemIds) do
            local info = self.m_itemInfo[itemId]
            local point = tonumber(info.point)
            point = (info.times - info.lastTimes) * point
            if point > 0 then
                local str = _lang_2("3140500", getLang(info.name), CC_ITOA(point))
                CCCommonUtilsForLua:call("flyHint", "dailyActive_icon.png", _lang("133104"),str, 3, 0, false, 0.2)
            end
        end
    end
end

function NewDailyActiveController2025:canGetReward()
    local canGet = false
    for key, value in pairs(self.m_boxInfo) do
        if value.state == BOX_COMPLETE then
            canGet = true
            break
        end
    end
    return canGet
end

function NewDailyActiveController2025:onDailyQuestPush(dict)
	local tbl = dictToLuaTable(dict)
    if table_is_empty(tbl) then return end

    local quest = tbl.quest or {}
    self.m_weeklyActivePoints = tonumber(tbl.weekScore)
    local itemIds = {}
    for index, value in ipairs(quest) do
        local key = value.id
        self:updateItemInfo(key, value, true)
        if self:checkItemTip(key) then
            table.insert(itemIds, key)
        end
        self:setBoxTipsLagTime(key)
    end
    self:showItemTips(itemIds)
    self:updateActivePoint()
    self:updateBoxInfo()
    self:updateWeeklyBoxInfo()
end

function NewDailyActiveController2025:fireEventRef(newKey,dict)
    if newKey == "updateDailyActiveRds" then
        local dailyTaskId = dict:valueForKey("dailyTaskId2025")
        if dailyTaskId then
            self.m_HaveDailyTaskIds = dailyTaskId:getCString()
        end
        local weekTaskRewardId = dict:valueForKey("weekTaskRewardId2025")
        if weekTaskRewardId then
            self.m_HaveWeeklyTaskIds = weekTaskRewardId:getCString()
        end
    elseif newKey == "setQuicklyItem" then 
        self.m_quicklyItem = dict:valueForKey("k2"):getCString()
    elseif newKey == "setHasUnlockItem" then 
        self.m_hasUnlockItem = dict:objectForKey("hasUnlockItem"):getValue()
    elseif newKey == "setTomorrowTime" then 
        self.m_tomorrowTime = GlobalData:call("shared"):getProperty("tomorrow_time")
    elseif newKey == "getCompleteRewardDes" then 
        self:getCompleteRewardDes(dict)
    end 
end

function NewDailyActiveController2025:getCompleteRewardDes(dict)
    local names = ""
    for index, value in ipairs(self.m_boxInfo) do
        if value.state == BOX_COMPLETE then
            local name = ""
			for index, itemData in ipairs(value.info or {}) do
                local itemType = tonumber(itemData.type)
                if itemType == RewardTypeConfig.R_GOODS then
                    local itemId = itemData.value.id
                    local toolInfo = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
                    if toolInfo then
                        name = toolInfo:call("getName")
                    end
                else
                    name = RewardController:call("getInstance"):call("getNameByType", itemType)
                end
			end
            if not string.isNilOrEmpty(name) then
                local preStr = string.isNilOrEmpty(names) and "" or ";"
                names = names .. preStr ..name
            end
        end
    end
    dict:setObject(CCString:create(names), "names")
end

function NewDailyActiveController2025:updateBoxTips()
    if not CCCommonUtilsForLua:call("isTestPlatformAndServer", "DailyBoxTip") then
        return
    end

    local flag = CCUserDefault:sharedUserDefault():getBoolForKey("ISetting_DailyActiveBoxTip",true)
    local mainCityLv = FunBuildController:call("getMainCityLv")
    local viewcnt = PopupViewController:call("getCurrViewCount")
    if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN and flag and mainCityLv >= 4 and viewcnt == 0 and self.m_lastBoxTipId ~= 0 then
        local tempTipsId = 0
        for key, v1 in pairs(self.m_boxTipShow) do
            for index, v2 in ipairs(self.m_boxInfo) do
                if v1 ~= 1 and key == v2.point and self.m_activePoints >= tonumber(v2.point) then
                    tempTipsId = key
                    self.m_boxTipShow[key] = 1
                end
            end
        end
        if tempTipsId ~= 0 then
            local view = Drequire("game.NewDailyActive2025.DailyActiveBoxTips2025"):create(tempTipsId,self.m_boxIndex[tempTipsId])
	        PopupViewController:call("addPopupView", view)
        end
    end
end

function NewDailyActiveController2025:onEnterFrame(dt)
    if self.m_boxTipsLagTime > 0 then
        self.m_boxTipsLagTime = self.m_boxTipsLagTime - dt
    end
    if self.m_boxTipsLagTime == 0 then
        self:updateBoxTips()
    end
end

function NewDailyActiveController2025:purge()
    instance = nil
end

return NewDailyActiveController2025

