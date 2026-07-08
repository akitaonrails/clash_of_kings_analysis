local ClashSettlementController = class("ClashSettlementController")
local _instance = nil
function ClashSettlementController.getInstance()
	if _instance == nil then
		_instance = ClashSettlementController.new()
	end
	return _instance
end

function ClashSettlementController:ctor()
	self.activityId = "57750"
    self.m_data = {}
    self.m_myRank = {}
    self.m_rankInfo = {}
   
    self.m_previewEndTime = 0 
    self.m_startTime = 0
    self.m_endTime = 0
    self.m_currentRoundStartTime = 0
    self.m_currentRoundEndTime = 0
    self.m_nextRoundStartTime = 0
    self.m_curRoundRankRewardTime = 0
    self.m_currentRoundRankRewardEndTime = 0
    self.m_openFamousCity = ""
    self.m_famousCityPoint = -1 --名城点
    self.m_tasksMap = {} -- 任务
    self.m_taskIds = {}
    self.m_tasksGoList = {} -- 任务获取列表
    self.m_nowStageNum = 0 -- 目前所处阶段
    self.m_guardKillEndTime = 0
    self.m_famousCityEndTime = 0
end

-- 必须实现的函数，按钮显示
function ClashSettlementController:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("clash_of_tribe") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    local inRound = self:checkInRound()
    local resOk = DynamicResourceController2:call("checkDynamicResource", "ClashSettlement_face")
    local whiteUidState = ActivityController.getInstance():checkActWhiteUid()
    open = open and inRound and resOk and whiteUidState

    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function ClashSettlementController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function ClashSettlementController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.ClashSettlement.ClashSettlementView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function ClashSettlementController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function ClashSettlementController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "ClashSettlement_face")
    local icon = "clashsettlement_icon.png"
	local scale = 0.65
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function ClashSettlementController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqData(true)
        return 0
    end
    
    local count = 0
    local tasks = self:getTasksData()
    for key, v in pairs(tasks) do
        if v.state == "1" then
            count = count + 1
        end
    end
    return count
end

function ClashSettlementController:getStateByTime( )
    local nowTime = GlobalData:call("getTimeStamp")
    local startTime = atoi(self.m_startTime)/1000 or 0 
    local endTime = atoi(self.m_endTime)/1000 or 0 
    local roundEndTime = atoi(self.m_currentRoundRankRewardEndTime)/1000 or 0 
    if self.m_previewEndTime ~= nil and self.m_previewEndTime ~= 0 then
        startTime = atoi(self.m_previewEndTime)/1000
    end
    local rankEndTime = atoi(self.m_curRoundRankRewardTime)/1000 or 0
    --1预告期 2灰度 3进行中 4结算
    if startTime == 0 and endTime == 0 then
    	return -1, -1
	end
    if nowTime < startTime then
        return 1, startTime - nowTime 
    end
    if nowTime >= startTime and nowTime < rankEndTime then
        return 3, rankEndTime - nowTime
    end
    if nowTime >= rankEndTime and nowTime < roundEndTime then
        return 4, roundEndTime - nowTime
    end

    return 4, -1
end

function ClashSettlementController:checkInRound( )
    local obj = ActivityController:call("getActObj", self.activityId)
    local nowTime = GlobalData:call("getTimeStamp")
    local roundStartTime = 0
    local roundEndTime = 0
    local nextStartTime = 0
    if obj then
        roundStartTime = obj.currentRoundStartTime
        roundEndTime = obj.currentRoundRankRewardEndTime
        nextStartTime = obj.nextRoundStartTime
    end
    if not table.isNilOrEmpty(self.m_data) then
        roundStartTime = self.m_data.currentRoundStartTime
        roundEndTime = self.m_data.currentRoundRankRewardEndTime
        nextStartTime = self.m_data.nextRoundStartTime
    end
    roundStartTime = atoi(roundStartTime)/1000 or 0 
    roundEndTime = atoi(roundEndTime)/1000 or 0 
    nextStartTime = atoi(nextStartTime)/1000 or 0
    if nowTime < roundStartTime then
        return false
    end
    if nowTime >= roundEndTime and nowTime < nextStartTime then
        return false
    end
    return true
end

function ClashSettlementController:reqData(updMain)
    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('clashSettlement.data', params, nil, function ( tbl )
        self:parseData(tbl,updMain)
        CCSafeNotificationCenter:postNotification("MSG_CLASHSETTLEMENT_DATA")
    end)
end

-- 领取任务奖励
function ClashSettlementController:reqGetTaskReward(taskId)
    local params = {{"activityId",CCString:create(self.activityId)},{"taskId",CCString:create(taskId)}}
    utils.requestServer('clashSettlement.taskReceive', params, nil, function ( tbl )
        if tbl.rewards then
            createTableFlyReward(tbl.rewards)
        end
        self:updateTaskByData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_CLASHSETTLEMENT_REWARD")
        self:pushUpdateTipCountMsg(true)
    end)
end

-- 获取排行榜
function ClashSettlementController:reqGetRank(pageIndex)
    local params = {{"activityId",CCString:create(self.activityId)},{"page",CCInteger:create(pageIndex)}}
    utils.requestServer('clashSettlement.getRank', params, nil, function ( tbl )
        self:parseRankData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_CLASHSETTLEMENT_RANK")
    end)
end

function ClashSettlementController:reqSupplyReward()
    utils.requestServer('clashSettlement.receiveSubReward', nil, nil, function ( tbl, params )
        if not table.isNilOrEmpty(tbl.rewards) then
            createTableFlyReward(tbl.rewards)
        end
        CCSafeNotificationCenter:postNotification("MSG_CLASHSETTLEMENT_SUPPLYREWARD", params)
    end )
end

function ClashSettlementController:parseData(tbl,updMain)
    self.m_data = tbl
    if tbl.startTime then
        self.m_startTime = tbl.startTime
    end
    if tbl.endTime then
        self.m_endTime = tbl.endTime
    end
    if tbl.previewEndTime then
        self.m_previewEndTime = tbl.previewEndTime
    end
    if tbl.currentRoundStartTime then
        self.m_currentRoundStartTime = tbl.currentRoundStartTime
    end
    if tbl.currentRoundEndTime then
        self.m_currentRoundEndTime = tbl.currentRoundEndTime
    end
    if tbl.nextRoundStartTime then
        self.m_nextRoundStartTime = tbl.nextRoundStartTime
    end
    if tbl.currentRoundRankRewardTime then
        self.m_curRoundRankRewardTime = tbl.currentRoundRankRewardTime
    end
    if tbl.currentRoundRankRewardEndTime then
        self.m_currentRoundRankRewardEndTime = tbl.currentRoundRankRewardEndTime
    end
    if tbl.famousCityPoint then
        self.m_famousCityPoint = tbl.famousCityPoint
    end
     if tbl.openFamousCity then
        self.m_openFamousCity = tbl.openFamousCity
    end
    if tbl.stage then
        self.m_nowStageNum = atoi(tbl.stage) -- 有可能策划会拓展3、4阶段，服务器直接带下来当前阶段
    end
    if tbl.guardKillEndTime then
        self.m_guardKillEndTime = tbl.guardKillEndTime
    end
    if tbl.famousCityEndTime then
        self.m_famousCityEndTime = tbl.famousCityEndTime
    end
    for key, value in pairs(tbl.tasks or {}) do
        local temp = {}
        local taskGo = {}
        local taskGoMap = {}
        for i, v in ipairs(value.taskInfo) do
            if not taskGoMap[v.desc] then -- 因为taskType可能重复，改为用desc分类
                local taskGoData = {taskType=v.taskType, go=v.go, goType=v.goType, taskDesc=v.taskDesc, isJumpUI=v.isJumpUI}
                taskGoMap[v.desc] = taskGoData
                table.insert(taskGo, taskGoData)
            end
            if v.nextId and v.nextId ~= "0" then
                temp[v.nextId] = {preId = v.taskId}
            end
            local onetask = temp[v.taskId] or {}
            if not string.isNilOrEmpty(onetask.preId) then
                v.preId = onetask.preId
            end
            temp[v.taskId] = v
            self.m_taskIds[v.taskId] = v
        end
        self.m_tasksMap[atoi(value.stage)] = temp
        self.m_tasksGoList[atoi(value.stage)] = taskGo
    end
    self:pushUpdateTipCountMsg(updMain)
end

-- 检查活动进行期开关
function ClashSettlementController:getActRunningOpenKey()
    return "clash_of_tribe_client_show"
end

function ClashSettlementController:getInfo()
    return self.m_data
end

-- 获取任务
function ClashSettlementController:getTasksData(isSort)
    local taskList = {}
    for stage, tasks in pairs(self.m_tasksMap) do
        for key, value in pairs(tasks) do
            if isSort then
                local orderNum = atoi(value.state)
                if value.state ~= "2" then
                    orderNum = value.state == "1" and 0 or 1
                end
                value.order = orderNum
                value.stage = stage
            end
            if self:checkTaskShow(value) then
                table.insert(taskList, value)
            end
        end
    end
    
    if isSort then
        table.sort(taskList, function(a,b)
            if a.order == b.order then
                if a.stage == b.stage then 
					return atoi(a.taskId) < atoi(b.taskId)
				else
                    return tonumber(a.stage) > tonumber(b.stage)
				end
            else
                return atoi(a.order) < atoi(b.order)
            end
        end)
    end

    return taskList
end

-- 检查任务是否可展示
function ClashSettlementController:checkTaskShow(onetask)
    if not onetask then return false end
    if not string.isNilOrEmpty(onetask.preId) then
        local preTask = self.m_taskIds[onetask.preId] or {}
        if preTask.state ~= "2" then
            return false
        end
    end
    return true
end

-- 获取任务获取列表
function ClashSettlementController:getTasksGoList()
    local stageNum = self.m_nowStageNum
    local temp = self.m_tasksGoList[stageNum] or {}
    return temp
end

function ClashSettlementController:getSelfRankInfo()
    return self.m_myRank
end

function ClashSettlementController:parseRankData(tbl)
    if tbl.infoDic.activityId ~= self.activityId then
        return
    end
    if tbl.selfRankInfo then
        self.m_myRank = tbl.selfRankInfo
    end
    self.m_rankInfo.totalPage = atoi(tbl.totalPage)
    if tbl.rankInfoList then
        local rankMap = self.m_rankInfo.list or {}
        local rankTop3 = self.m_rankInfo.rankTop3 or {}
        if atoi(tbl.totalPage) > 0 then
            rankMap[tbl.infoDic.page] = tbl.rankInfoList or {}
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
        self.m_rankInfo.rankArray = merge
        self.m_rankInfo.list = rankMap
        self.m_rankInfo.rankTop3 = rankTop3
    end
end

function ClashSettlementController:getRankList()
    local rankTop3 = self.m_rankInfo.rankTop3 or {}
    local rankArray = self.m_rankInfo.rankArray or {}
    return rankTop3,rankArray
end

function ClashSettlementController:updateTaskByData(data, updMain)
    if not self:checkOpen() then return end
    if not data or not data.taskId then
        return
    end
    local stageNum = self.m_nowStageNum
    local tasks = self.m_tasksMap[stageNum] or {}
    for key, v in pairs(tasks) do
        local canGet = false
        if key == data.taskId then
            v.state = data.state
            v.curNum = data.curNum
            self.m_taskIds[data.taskId] = v
            if updMain and data.state == "1"  then
                self:pushUpdateTipCountMsg(true)
            end
            CCSafeNotificationCenter:postNotification("MSG_CLASHSETTLEMENT_TASK")
            break
        end
    end
end

function ClashSettlementController:refreshScore(data)
    if not self:checkOpen() then return end
    if not data then return end
    if data.newScore then
        self.m_data.selfScore = data.newScore
        CCSafeNotificationCenter:postNotification("MSG_CLASHSETTLEMENT_TASK")
    end
end

function ClashSettlementController:checkProtectCover()
    if not self:checkOpen() then return false end
    local state = self:getStateByTime()
    if state == 3 and self.m_data.openFamousCity == "0" then
        return true
    end
    return false
end

function ClashSettlementController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
    -- local _stageNum = self.m_data.openFamousCity == "1" and 2 or 1
    local _stageNum = self.m_nowStageNum
	local key = "CLASHSETTLEMENT_RED_SAVE_" .._playerUid.."_".. startTime.."_".._stageNum
    return key
end

function ClashSettlementController:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function ClashSettlementController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function ClashSettlementController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

return ClashSettlementController