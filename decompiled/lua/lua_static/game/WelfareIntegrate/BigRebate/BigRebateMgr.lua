-- @Author:fenghaibin 
-- @Date: 2020-12-24
-- @Description: 钜惠返利 信息管理类

local BigRebateMgr = class("BigRebateMgr")

local _instance = nil
function BigRebateMgr.getInstance()
    if not _instance then 
        _instance = BigRebateMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function BigRebateMgr:purge()
    self.m_curData = nil
end

function BigRebateMgr:getActId(  )
    return "57591"
end

-- 活动是否开启
function BigRebateMgr:isOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("great_benefits_rebate") and self:isResReady() then 
        local obj = ActivityController:call("getActObj", self:getActId())
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            self.startTime = sT
            self.endTime = eT
            local nowtime = getWorldTime()
            if nowtime >= sT  and nowtime < eT then
                self:reqData()
                return true
            end
        end
    end
    return false
end

-- 请求打开界面数据
function BigRebateMgr:reqData()
    utils.requestServer( 'benefits_rebate.info', nil, nil, function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if self.rewardList then
            self:getRefreshViewEvent():emit(tbl)
        else
            self:reqRewards()
        end
	end )
end

function BigRebateMgr:reqFreeReward( )
    utils.requestServer("benefits_rebate.dailyReward",nil,nil,function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        self.m_curData.nextFreeTime = tbl.nextFreeTime
        self:getRefreshViewEvent():emit(self.m_curData)
        self:pushUpdateTipCountMsg()
    end)
end

function BigRebateMgr:reqBuyReward( exchangeId )
    utils.requestServer("benefits_rebate.reward",
    {{"giftId", CCString:create(exchangeId)}},nil,function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        local info = table.find(self.m_curData.giftInfo, function(cur)
            return cur.giftId == exchangeId
        end)
        if not table.isNilOrEmpty(info) then
            info.nextRebateTime = tbl.nextRebateTime
            info.rebateDay = tbl.rebateDay
        else
            self:reqData()
        end
        self:getRefreshViewEvent():emit(self.m_curData)
        self:pushUpdateTipCountMsg()
    end)
end

function BigRebateMgr:reqAllReward( )
    utils.requestServer("benefits_rebate.getAllReward",nil,nil,function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        self.m_curData = tbl
        self:getRefreshViewEvent():emit(self.m_curData)
        self:pushUpdateTipCountMsg()
    end)
end

function BigRebateMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    self.m_allRewardList = {}
    for _,v in ipairs(self.m_curData.giftInfo) do
        table.insert(self.m_allRewardList, v.reward)
    end
end

function BigRebateMgr:reqRewards()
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

function BigRebateMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function BigRebateMgr:onGetRewardDetailBack(data,fromType)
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

function BigRebateMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function BigRebateMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function BigRebateMgr:getCurData()
    return self.m_curData
end

function BigRebateMgr:getUeserGiftInfo()
    if table.isNilOrEmpty(self.m_curData) 
    and string.isNilOrEmpty(self.m_curData.userqlf_info) then
        return
    end
    local usrTbl = string.split(self.m_curData.userqlf_info,';')
    return usrTbl
end

function BigRebateMgr:getMultipleRwdData()
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    return self.m_curData.reward_info
end

function BigRebateMgr:isResReady()
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainNew_face")
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("BigRebate_face"))
end

function BigRebateMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function BigRebateMgr:getNextFreeTime()
    return self.m_curData and atoi(self.m_curData.nextFreeTime)/1000 or 0
end

function BigRebateMgr:getCanBuyTime()
    return self.m_curData and atoi(self.m_curData.buyEndTime)/1000 or 0
end

function BigRebateMgr:getGiftInfo()
    return self.m_curData and self.m_curData.giftInfo or {} 
end

function BigRebateMgr:getLocalData()
    local tabTextTbl = {}
    local tabTextStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "page_text")
    if not string.isNilOrEmpty(tabTextStr) then
        tabTextTbl = string.splitNSep(tabTextStr, "|;")
    end
    return tabTextTbl
end

function BigRebateMgr:getNameByExchangeId(exchangeId)
    local tabTextTbl = self:getLocalData()
    local nameInfo = table.find(tabTextTbl, function(cur)
        return cur[1] == exchangeId
    end)
    return nameInfo and nameInfo[2] or '5600250'
end

function BigRebateMgr:isCanGetFreeRwd()
    local freeTime = self:getNextFreeTime()
    if freeTime == 0 then
        return false
    end
    local curTime = getTimeStamp()
    return curTime > freeTime
end

function BigRebateMgr:getGiftRwdCount()
    local giftInfo = self:getGiftInfo()
    if table.isNilOrEmpty(giftInfo) then
        return 0
    end
    local curTime = getTimeStamp()
    local allTbl = table.findAll(giftInfo, function(cur)
        if string.isNilOrEmpty(cur.nextRebateTime) then
            return false
        end
        local nextTime = tonumber(cur.nextRebateTime) / 1000
        return curTime > nextTime
    end)
    return allTbl and #allTbl or 0
end

function BigRebateMgr:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateBigRebate"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function BigRebateMgr:getRedDotCount()
    local redCount = 0
    if self:isCanGetFreeRwd() then
        redCount = redCount + 1
    end
    local giftRwdCount = self:getGiftRwdCount()
    redCount = redCount + giftRwdCount
    return redCount
end

function BigRebateMgr:getMaxCellIdx()
    local giftInfo = self:getGiftInfo()
    return giftInfo and #giftInfo - 1 or 0
end

return BigRebateMgr
