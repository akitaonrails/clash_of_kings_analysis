local MonsterHuntingController = class("MonsterHuntingController")
local _instance = nil
function MonsterHuntingController.getInstance()
	if _instance == nil then
		_instance = MonsterHuntingController.new()
	end
	return _instance
end

function MonsterHuntingController:ctor()
	self.activityId = "57751"
    self.m_data = {}
    self.m_rewards = {} -- 任务
    self.m_rankInfo = {}
    self.m_myRankInfo = {}
    self.rankReward = ""
    self.m_currentStage = -1
    self.m_state = -1
    self.m_endTime = 0
    self.m_showStartTime = 0
    self.m_showEndTime = 0
    self.m_nowStageNum = 1
    self.m_tasksGoList = {} -- 任务跳转列表
end

-- 必须实现的函数，按钮显示
function MonsterHuntingController:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("festival_wildmonster") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    -- 判断城堡等级
    local castle_level = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "castle_level")
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < atoi(castle_level) then
        open = false
    end
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function MonsterHuntingController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function MonsterHuntingController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.MonsterHunting.MonsterHuntingView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function MonsterHuntingController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function MonsterHuntingController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "ClashSettlement_face")
    local icon = "MonsterHunting_icon.png"
	local scale = 0.6
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function MonsterHuntingController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqData(true)
        return 0
    end
    
    local count = 0
    local rewards = self:getRewardsData()
    local rewardInfo = rewards.rewardInfo or {}
    for i, v in ipairs(rewardInfo) do
        if v.state == "1" then
            count = count + 1
        end
    end
    if count == 0 then
        count = self:checkRedPoint() and 1 or 0
    end
    return count
end

----------------------------cfg start------------------------------------
function MonsterHuntingController:lazyInitXmlData()
	if not self.initXml then
		self:getTaskCfg()
		self.initXml = true
	end
end

function MonsterHuntingController:getTaskCfg()
    if not self.m_taskData then
        self.m_taskData = luaXmlController:getGroupByKey('luaxml_festival_daily_task')
    end
    return self.m_taskData
end

function MonsterHuntingController:getTaskCfgById(id)
    self:getTaskCfg()
    return self.m_taskData[id]
end
----------------------------cfg end------------------------------------

-- 请求活动数据
function MonsterHuntingController:reqData(updMain)
    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('wild_monster_festival.data', params, nil, function ( tbl )
        self:parseData(tbl,updMains)
        CCSafeNotificationCenter:postNotification("MSG_MonsterHunting_DATA")
    end)
end

-- 领取任务奖励
function MonsterHuntingController:reqGetTaskReward(taskId)
    local params = {{"stage",CCInteger:create("0")},{"id",CCString:create(taskId)}}
    utils.requestServer('wild_monster_festival.reward', params, nil, function ( tbl )
        if tbl.rewardArr then
            createTableFlyReward(tbl.rewardArr)
        end
        if tbl.rewards then
            self.m_rewards = clone(tbl.rewards or {})
        end
        CCSafeNotificationCenter:postNotification("MSG_MonsterHunting_REWARD")
        self:pushUpdateTipCountMsg(true)
    end)
end

-- 获取排行榜
function MonsterHuntingController:reqGetRank(pageIndex)
    local params = {{"activityId",CCString:create(self.activityId)},{"stage", CCInteger:create(0)},{"page",CCInteger:create(pageIndex)}}
    utils.requestServer('wild_monster_festival.rank_info', params, nil, function ( tbl )
        self:parseRankData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_MonsterHunting_RANK")
    end)
end

function MonsterHuntingController:parseData(tbl,updMain)
    self.m_data = tbl
    if tbl.state then
        self.m_state = tonumber(tbl.state)
    end
    if tbl.currentStage then
        self.m_currentStage = atoi(tbl.currentStage)
    end
    if tbl.endTime then
        self.m_endTime = tbl.endTime
    end
    if tbl.showStartTime then
        self.m_showStartTime = tbl.showStartTime
    end
    if tbl.showEndTime then
        self.m_showEndTime = tbl.showEndTime
    end
    if tbl.stages and #tbl.stages > 0 then
        self.rankReward = tbl.stages[1].rankReward
    end
   
    for key, value in pairs(tbl.tasks or {}) do
        local taskGo = {}
        local taskGoMap = {}
        for i, v in ipairs(value.taskInfo) do
            if not taskGoMap[v.taskType] then 
                local taskGoData = {taskType=v.taskType, go=v.task_go, goType=v.go_type, taskDesc=v.desc, isJumpUI=v.isJumpUI, 
                                    targetNum=v.target_num, reward=v.reward}
                taskGoMap[v.taskType] = taskGoData
                table.insert(taskGo, taskGoData)
            end
        end
        self.m_tasksGoList[key] = taskGo
    end
    if tbl.rewards then
        self.m_rewards = clone(tbl.rewards or {})
    end
    self:pushUpdateTipCountMsg(updMain)
end

function MonsterHuntingController:getInfo()
    return self.m_data
end

function MonsterHuntingController:getRewardsData()
    return self.m_rewards
end

-- 获取任务跳转数据
function MonsterHuntingController:getTasksGoList()
    local temp = self.m_tasksGoList[self.m_nowStageNum] or {}
    return temp
end

function MonsterHuntingController:getSortRewardsData()
    local rewards = self.m_rewards
    if rewards.rewardInfo then
        for index, value in ipairs(rewards.rewardInfo or {}) do
            local orderNum = atoi(value.state)
            if value.state ~= "2" then
                orderNum = value.state == "1" and 0 or 1
            end
            value.order = orderNum
        end
        table.sort(rewards.rewardInfo, function(a,b)
            if a.order == b.order then
				return atoi(a.id) < atoi(b.id)
			else
				return atoi(a.order) < atoi(b.order)
			end
        end)
    end
    return rewards
end

function MonsterHuntingController:getSelfRankInfo()
    return self.m_myRankInfo
end

function MonsterHuntingController:parseRankData(tbl)
    if tbl.infoDic.activityId ~= self.activityId then
        return
    end
    
    for k,v in pairs(tbl.allRankInfo or {}) do
        local rankMap = self.m_rankInfo.list or {}
        local rankTop3 = self.m_rankInfo.rankTop3 or {}
        if atoi(v.pageNum) > 0 then
            rankMap[tbl.infoDic.page] = v.rankArray or {} --每一页数据存到map里
        end
        local merge = {}
        for key, pageList in pairs(rankMap) do
            for k2, v2 in pairs(pageList) do
                local rankNum = atoi(v2.rank)
                if rankNum>0 and rankNum<=3 then
                    rankTop3[rankNum] = v2
                else
                    table.insert(merge,v2)
                end
            end
        end
        if #merge > 0 then
            table.sort(merge, function(a,b)
                return atoi(a.rank) < atoi(b.rank)
            end)
        end
        if v.myRank then
            self.m_myRankInfo = v.myRank
        end
        self.m_rankInfo.totalPage = atoi(v.pageNum)
        self.m_rankInfo.rankArray = merge
        self.m_rankInfo.list = rankMap
        self.m_rankInfo.rankTop3 = rankTop3
    end
end

function MonsterHuntingController:getRankList()
    local rankTop3 = self.m_rankInfo.rankTop3 or {}
    local rankArray = self.m_rankInfo.rankArray or {}
    return rankTop3,rankArray
end

function MonsterHuntingController:refreshTaskScore(data)
    if not self:checkOpen() then return end
    if not data then return end
    if data.points and self.m_rewards then
        self.m_rewards.points = data.points
        local canGet = false
        for i, v in ipairs(self.m_rewards.rewardInfo or {}) do
            if v.state == "0" and atoi(data.points) >= atoi(v.needPoint) then
                v.state = "1"
                canGet = true
            end
        end
        if canGet then
            self:pushUpdateTipCountMsg(true)
        end
        CCSafeNotificationCenter:postNotification("MSG_MonsterHunting_TASK")
    end
end

function MonsterHuntingController:getGameTimeStr(state, endTime)
    local nowTime = GlobalData:call("getWorldTime")
    local str = "" -- 活动倒计时 剩余查看时间
    if state == ANNI11_ACT_STATE.SHOW then -- 结算中
        return getLang("52666044")..CC_SECTOA(endTime - nowTime)
    end
    if state == ANNI11_ACT_STATE.RUNNING then -- 进行中
        return getLang("671104")..CC_SECTOA(endTime - nowTime)
    end
    return str
end

function MonsterHuntingController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local playerUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local key = "MONSTERHUNTING_RED_SAVE_"..playerUid.."_"..startTime
    return key
end

function MonsterHuntingController:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function MonsterHuntingController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function MonsterHuntingController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("MonsterHunting"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

return MonsterHuntingController