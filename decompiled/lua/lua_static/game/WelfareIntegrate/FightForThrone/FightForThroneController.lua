local FightForThroneController = class("FightForThroneController")
local _instance = nil
function FightForThroneController.getInstance()
	if _instance == nil then
		_instance = FightForThroneController.new()
	end
	return _instance
end

FightForThroneController.ACT_STATE = {
    PREVIEW = 0,               -- 预览(预告期)
    RUNNING = 1,               -- 进行中
    SHOW = 2,                  -- 结算
    REST = 3,                  -- 空闲休整
}

function FightForThroneController:ctor()
	self.activityId = "57769"
    self.m_data = {}
    self.m_startTime = 0
    self.m_endTime = 0
    self.m_currentRoundStartTime = 0
    self.m_currentRoundEndTime = 0
    self.m_nextRoundStartTime = 0
    self.m_nowStageNum = 0 -- 目前所处阶段
    self.m_myPoints = 0
    self.m_myRankNum = -1
    self.m_occupyData = {}
    self.m_rewardPoints = {}
    self.m_rewardRank = {}
    self.m_myRankInfo = {}
    self.m_rankList = {}
end

-- 必须实现的函数，按钮显示
function FightForThroneController:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("2026_fight_throne") then
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    local inRound = self:checkInRound()
    local resOk = DynamicResourceController2:call("checkDynamicResource", "FightForThrone_face")
    if not resOk then
        CCLoadSprite:call("loadDynamicResourceByName", "FightForThroneBg_face")
        CCLoadSprite:call("loadDynamicResourceByName", "FightForThrone_face")
    end
    open = open and inRound and resOk

    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FightForThroneController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function FightForThroneController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function FightForThroneController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function FightForThroneController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "FightForThrone_face")
    local icon = "fft_icon.png"
	local scale = 0.65
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function FightForThroneController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqData(true)
        return 0
    end
    
    local count = 0
    -- todomark
    return count
end

function FightForThroneController:checkInRound( )
    local obj = ActivityController:call("getActObj", self.activityId)
    local nowTime = GlobalData:call("getTimeStamp")
    local roundStartTime = 0
    local roundEndTime = 0
    local nextStartTime = 0
    local nowStageNum = -1
    if obj then
        roundStartTime = obj.currentRoundStartTime
        roundEndTime = obj.currentRoundEndTime
        nextStartTime = obj.nextRoundStartTime
        nowStageNum = obj.nowStageNum
    end
    if not table.isNilOrEmpty(self.m_data) then
        roundStartTime = self.m_data.phaseStart
        roundEndTime = self.m_data.phaseEnd
        nextStartTime = self.m_data.nextKeyTime
        nowStageNum = atoi(self.m_data.phase)
    end
    if (nowStageNum == 3 or nowStageNum < 0) then return false end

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

function FightForThroneController:reqData(updMain)
    utils.requestServer('throneFight2026.data', nil, nil, function ( tbl )
        self:parseData(tbl,updMain)
        CCSafeNotificationCenter:postNotification("MSG_FIGHTFORTHRONE_DATA")
    end)
end

-- 获取排行榜
function FightForThroneController:reqGetRank(pageIndex)
    utils.requestServer('throneFight2026.getScoreRank', nil, nil, function ( tbl )
        self:parseRankData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_FIGHTFORTHRONE_RANK")
    end)
end

function FightForThroneController:parseData(tbl,updMain)
    self.m_data = tbl
    if tbl.startTime then
        self.m_startTime = tbl.startTime
    end
    if tbl.endTime then
        self.m_endTime = tbl.endTime
    end
    if tbl.phaseStart then
        self.m_currentRoundStartTime = tbl.phaseStart
    end
    if tbl.phaseEnd then
        self.m_currentRoundEndTime = tbl.phaseEnd
    end
    if tbl.nextKeyTime then
        self.m_nextRoundStartTime = tbl.nextKeyTime
    end
    if tbl.phase then
        self.m_nowStageNum = atoi(tbl.phase)
    end
    self:parseOccupyData(tbl)
    self:parseRewardPoints(tbl)
    self:parseRewardRank(tbl)
    if tbl.myPoints then
        self.m_myPoints = tbl.myPoints
    end
    if tbl.myRank then
        self.m_myRankNum = tbl.myRank
    end
    self:pushUpdateTipCountMsg(updMain)
end

function FightForThroneController:getInfo()
    return self.m_data
end

function FightForThroneController:parseOccupyData(tbl)
    local showData = {}
    if tbl.currentOccupy then
        local tempCurrentOccupy = clone(tbl.currentOccupy or {})
        tempCurrentOccupy.showType = 1
        tempCurrentOccupy.subType = 1
        table.insert(showData,tempCurrentOccupy)
    end
    if tbl.myLeague then
        local tempMyLeague = clone(tbl.myLeague or {})
        tempMyLeague.showType = 1
        tempMyLeague.subType = 2
        table.insert(showData,tempMyLeague)
    end
    local _occupyRankList = tbl.occupyRankList or {}
    for i,v in ipairs(_occupyRankList) do
        local temp = clone(v or {})
        temp.showType = 2
        temp.subType = i==1 and 3 or 4
        if i == #_occupyRankList then
            temp.hideLine = true
        end
        table.insert(showData,temp)
    end
    self.m_occupyData = showData
end

function FightForThroneController:parseRewardPoints(tbl)
    if table.isNilOrEmpty(tbl.rewardPoints) then
        return
    end
    local rewardPointsData = {}
    local list = {}
    local rewardPoints = tbl.rewardPoints
    local curPointIdx = -1
    table.sort(rewardPoints,function(a,b)
        return atoi(a.point) > atoi(b.point)
    end)
    for i,v in ipairs(rewardPoints) do
        local temp = clone(v or {})
        temp.showType = 3
        if curPointIdx<0 and atoi(self.m_data.myPoints) > atoi(v.point) then
            temp.isLight = true
            curPointIdx = i
        end
        table.insert(rewardPointsData,temp)
        local rewards = GlobalData:call("getCachedRewardData",  v.rewardId)
        if not rewards then
            table.insert(list,v.rewardId)
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
    self.m_rewardPoints = rewardPointsData
end

function FightForThroneController:parseRewardRank(tbl)
    if table.isNilOrEmpty(tbl.rankingRewards) then
        return
    end
    local rewardRankData = {}
    local list = {}
    local rewardRank = tbl.rankingRewards
    table.sort(rewardRank,function(a,b)
        return atoi(a.rank) < atoi(b.rank)
    end)
    for i,v in ipairs(rewardRank) do
        local temp = clone(v or {})
        table.insert(rewardRankData,temp)
        local rewards = GlobalData:call("getCachedRewardData",  v.rewardId)
        if not rewards then
            table.insert(list,v.rewardId)
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
    self.m_rewardRank = rewardRankData
end

function FightForThroneController:getSelfRankInfo()
    return self.m_myRankInfo
end

function FightForThroneController:parseRankData(tbl)
    if tbl.myRankInfo then
        self.m_myRankInfo = tbl.myRankInfo
    end
    if tbl.rankList then
        self.m_rankList = tbl.rankList
    end
    self:parseRewardRank(tbl)
end

function FightForThroneController:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "FIGHTFORTHRONE_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

function FightForThroneController:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function FightForThroneController:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function FightForThroneController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

function FightForThroneController:showTreatmentView()
    local ctl =  require("game.Treatment.TreatmentCtl").getInstance()
    local function callBack(tbl)
        tbl.viewTreatmentType = 2
        local view = Drequire("game.Treatment.TreatmentView"):create(tbl)
        PopupViewController:addPopupInView(view)
    end
    ctl:reqTreatmentInfo(2,callBack)
end

return FightForThroneController