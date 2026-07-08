-- 周年庆阶段活动新兵种Ctl
local StageTaskNAController = class("StageTaskNAController")
local _instance = nil
function StageTaskNAController.getInstance()
	if _instance == nil then
		_instance = StageTaskNAController.new()
	end
	return _instance
end

function StageTaskNAController:ctor()
	self.activityId = "57729"
    self.m_data = {}
    self.m_stageList = {}
    self.m_tasks = {} -- 途径
    self.m_rewards = {} -- 任务
    self.m_rankList = {}
    self.m_myRank = {}
    self.m_allRankInfo = {}
    self.m_currentStage = -1
    self.m_state = -1
    self.m_endTime = 0

    self.cmd = Drequire("game.anniversary11.StageTaskNA.StageTaskNACmd"):create(self)
end

-- 必须实现的函数，按钮显示
function StageTaskNAController:checkOpen()
    -- if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("festival_dailytask_a") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function StageTaskNAController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function StageTaskNAController:createView(viewSize)
    local view = Drequire("game.anniversary11.StageTaskNA.StageTaskNAView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function StageTaskNAController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function StageTaskNAController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")
    local icon = "anni11NA_icon_57729.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function StageTaskNAController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self.cmd:reqData(nil,true)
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

function StageTaskNAController:getActDesc()
    local str = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "desc"))
    return str
end


function StageTaskNAController:getEffectBgAction()
    local str = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "bgEffectAction")
    return str == "1"
end

-- 检查活动进行期开关
function StageTaskNAController:getActRunningOpenKey()
    return "festival_dailytask_sub_a"
end

----------------------------cfg start------------------------------------
function StageTaskNAController:lazyInitXmlData()
	if not self.initXml then
		self:getTaskCfg()
		self.initXml = true
	end
end

function StageTaskNAController:getTaskCfg()
    if not self.m_taskData then
        self.m_taskData = luaXmlController:getGroupByKey('luaxml_festival_daily_task')
    end
    return self.m_taskData
end

function StageTaskNAController:getTaskCfgById(id)
    self:getTaskCfg()
    return self.m_taskData[id]
end
----------------------------cfg end------------------------------------

function StageTaskNAController:parseData(tbl,updMain)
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
    for key, value in pairs(tbl.stages or {}) do
        if value.stage == "0" then
            self.m_allRankInfo = value
        else
            self.m_stageList[atoi(value.stage)] = value
        end
    end
    for key, value in pairs(tbl.tasks or {}) do
        local taksInfo = {}
        for i, v in ipairs(value.taskInfo) do
            local oneTaskCfg = self:getTaskCfgById(v.taskId)
            if oneTaskCfg and oneTaskCfg.show ~= "0" then
                v.cfg = oneTaskCfg
                table.insert(taksInfo, v)
            end
        end
        self.m_tasks[atoi(value.stage)] = taksInfo
    end
    if tbl.rewards then
        self.m_rewards = clone(tbl.rewards or {})
    end
    self:pushUpdateTipCountMsg(updMain)
end

function StageTaskNAController:getInfo()
    return self.m_data
end

function StageTaskNAController:getStageList()
    return self.m_stageList
end

function StageTaskNAController:getRewardsData()
    return self.m_rewards
end

function StageTaskNAController:getSortRewardsData()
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
				return a.id < b.id
			else
				return atoi(a.order) < atoi(b.order)
			end
        end)
    end
    return rewards
end

function StageTaskNAController:getSelfRankInfo()
    return self.m_myRank
end

-- 积分来源
function StageTaskNAController:getTasks()
    return self.m_tasks
end

-- 通过阶段获取积分来源
function StageTaskNAController:getTasksByStage(stageNum)
    local temp = self.m_tasks[stageNum] or {}
    table.sort(temp, function(a,b)
        return a.taskId < b.taskId
    end)
    return temp
end

function StageTaskNAController:parseRankData(tbl)
    if tbl.infoDic.activityId ~= self.activityId then
        return
    end
    for k,v in pairs(tbl.allRankInfo or {}) do
        local temp = self.m_rankList[tonumber(tbl.stage)] or {}
        if not temp.list then
            temp.list = {}
        end
        if atoi(v.pageNum) > 0 then
            temp.list[tbl.infoDic.page] = v.rankArray or {}
        end
        local merge = {}
        for key, value in pairs(temp.list) do
            for j,v in ipairs(value) do
                table.insert(merge,v)
            end
        end
        temp.rankArray = merge
        if v.myRank then
            temp.myRank = v.myRank
            self.m_myRank = v.myRank
        end
        if v.pageNum then
            temp.pageNum = v.pageNum
        end
        if v.pageSize then
            temp.pageSize = v.pageSize
        end
        self.m_rankList[tonumber(tbl.stage)] = temp
    end
end

function StageTaskNAController:getRankList()
    return self.m_rankList
end

function StageTaskNAController:getRankInfoByStage(num,pageNum)
    local rankInfo = self.m_rankList and self.m_rankList[num] or {}
    local rankData = {}
    if pageNum ~= nil and not table.isNilOrEmpty(rankInfo.list) then
        for index = 0, pageNum do
            local arr = rankInfo.list[index] or {}
            for j,v in ipairs(arr) do
                table.insert(rankData,v)
            end
        end
    end
    return rankInfo,rankData
end

function StageTaskNAController:refreshFestivalDailyTask(data)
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
        CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_DAILY_TASK_NA")
    end
end

function StageTaskNAController:getGameTimeStr(state, endTime)
    local nowTime = GlobalData:call("getWorldTime")
    local str = "" -- 活动倒计时 剩余查看时间
    if state <= ANNI11_ACT_STATE.PREVIEW_REWARD then -- 预告
        return getLang("150889",CC_SECTOA(endTime - nowTime))
	end
    if state == ANNI11_ACT_STATE.SHOW then -- 结算中
        return getLang("52666044")..CC_SECTOA(endTime - nowTime)
    end
    if state == ANNI11_ACT_STATE.RUNNING then -- 进行中
        return getLang("671104")..CC_SECTOA(endTime - nowTime)
    end
    return str
end

function StageTaskNAController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "STAGE_TASKNA_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

function StageTaskNAController:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function StageTaskNAController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function StageTaskNAController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

return StageTaskNAController