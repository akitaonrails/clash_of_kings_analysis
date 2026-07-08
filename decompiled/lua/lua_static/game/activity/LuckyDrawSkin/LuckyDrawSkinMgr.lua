-- @Author:fenghaibin 
-- @Date: 2020-11-05
-- @Description: 幸运抽奖控制类

local superClass = require("game.controller.KpiActMgr")
local LuckyDrawSkinMgr = class("LuckyDrawSkinMgr",superClass)

local _instance = nil
function LuckyDrawSkinMgr.getInstance()
    if _instance == nil then
        _instance = LuckyDrawSkinMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LuckyDrawSkinMgr:ctor()
    superClass.ctor(self,"57578","LuckyDrawSkin_face","lucky_lottery")
	self.m_refreshViewEvent = utils.getEventClass():new()
end

function LuckyDrawSkinMgr:reqData( )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData  = tbl
        self:parseData()
        self:reqRewards()
        if self.rewardList then 
            self:getRefreshViewEvent():emit(tbl)
        end
    end)
end

function LuckyDrawSkinMgr:reqGetFestivalReward(round)
    utils.requestServer( 'festivalview.reward', 
    {{"activityId",CCString:create(self:getActId())}, {"round",CCInteger:create(round)}}, nil, function ( tbl )
        local roundInfo = table.find(self.m_curData.lotteryInfoArray, function(cur)
            return cur.round == round
        end)
        if not table.isNilOrEmpty(roundInfo) then
            roundInfo.userState = '2'
        end
        if not table.isNilOrEmpty(tbl.rewardArray) then
            createTableFlyReward(tbl.rewardArray)
        end  
        self.m_curData._fromReqRwd = true
        self:getRefreshViewEvent():emit(self.m_curData)
    end )
end

function LuckyDrawSkinMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    self.m_allRewardList = {}
    local info = self.m_curData.lotteryInfoArray
    if not table.isNilOrEmpty(info) then
        table.sort(info, function(a, b)
            return atoi(a.openTime) < atoi(b.openTime)
        end)
        for _,v in ipairs(info) do
            table.insertUnique(self.m_allRewardList, v.reward)
        end
    end
end

function LuckyDrawSkinMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function LuckyDrawSkinMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_allRewardList) do
        if not self:getRewards(v) then
            table.insertUnique(rewardIdList,v)
        end
    end
    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function LuckyDrawSkinMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function LuckyDrawSkinMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getRefreshViewEvent():emit(self.m_curData)
end

function LuckyDrawSkinMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function LuckyDrawSkinMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady(  ) then
            view = Drequire("game.activity.LuckyDrawSkin.LuckyDrawSkinView"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function LuckyDrawSkinMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function LuckyDrawSkinMgr:getCurRound()
    if table.isNilOrEmpty(self.m_curData) then
        return 1
    end
    local infoArray = self.m_curData.lotteryInfoArray
    if infoArray then
        local curTime = getTimeStamp() * 1000
        local info, idx = table.find(infoArray, function( cur )
            return curTime < atoi(cur.openTime)
        end)
        if not info then
            return #infoArray
        else
            return idx
        end
    end
end

function LuckyDrawSkinMgr:getIsFirstTimeInView()
    local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey("LuckyDrawSkinFirstInMarkTime", 0)
    local timestamp = GlobalDataCtr.getTimeStamp()
    if lastMarkTime == 0 or timestamp > lastMarkTime then 
        return true
    end
    return false
end

function LuckyDrawSkinMgr:isWinningByKey( key )
    if table.isNilOrEmpty(self.m_curData) or not key then
        return false
    end
    local info = self.m_curData.lotteryInfoArray
    for _,v in ipairs(info) do
        if v.lotteryNumber and string.find(v.lotteryNumber, key) then
            return true
        end
    end
    return false
end

return LuckyDrawSkinMgr
