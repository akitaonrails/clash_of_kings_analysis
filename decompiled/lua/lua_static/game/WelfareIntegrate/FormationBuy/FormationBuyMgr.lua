-- @Author:fenghaibin 
-- @Date: 2021-03-03
-- @Description: 阵法狂欢特惠 信息管理类

local FormationBuyMgr = class("FormationBuyMgr")

local _instance = nil
function FormationBuyMgr.getInstance()
    if not _instance then 
        _instance = FormationBuyMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function FormationBuyMgr:purge()
    self.m_curData = nil
end

function FormationBuyMgr:getActId(  )
    return "57604"
end

function FormationBuyMgr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('formation_train_preferential')
end

function FormationBuyMgr:getActMakeKey()
    return 'FormationBuyClickedMarkTime'
end

function FormationBuyMgr:getControlKey()
    return 'integrateFormationBuy'
end

-- 活动是否开启
function FormationBuyMgr:isOpen()
    if not isCrossServerNow() and self:isActFunOpen() and self:isResReady() then 
        local obj = ActivityController:call("getActObj", self:getActId())
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            local nowtime = getWorldTime()
            if nowtime >= sT  and nowtime < eT then
                if table.isNilOrEmpty(self.m_curData) then
                    self:reqData()
                end
                return true
            end
        end
    end
    return false
end

-- 请求打开界面数据
function FormationBuyMgr:reqData()
    utils.requestServer( 'formationTrainPre.data', nil, nil, function ( tbl )
        self.m_curData = tbl
        self:parseData()
        self:setRedDotCount()
        self:pushUpdateTipCountMsg()
        if self.rewardList then
            self:getRefreshViewEvent():emit(tbl)
        else
            self:reqRewards()
        end
	end )
end

function FormationBuyMgr:reqStageGradeReward( stageGrade )
    utils.requestServer("formationTrainPre.getReward",
    {{"stageGrade", CCInteger:create(stageGrade)}},nil,function ( tbl )
        local gradeData,cellIdx = table.find(self.m_curData.gradeInfo, function(cur)
            return cur.stageGrade == stageGrade
        end)
        if gradeData then
            gradeData.isReceive = '1'
            if not table.isNilOrEmpty(tbl.rewardArray) then
                if not self:getIsBuyLibao() then
                    createTableFlyReward(tbl.rewardArray)
                else
                    local rwdArr = luaToArray(tbl.rewardArray)    
                    local rwdInfo = RewardController:call("retReward", rwdArr)
                    CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
                end
            end
            self:setRedDotCount()
            self:pushUpdateTipCountMsg()
            self:getUpdateViewEvent():emit(self.m_curData, cellIdx, tbl.rewardArray)
        end
    end)
end

function FormationBuyMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    local gradeInfo = self.m_curData.gradeInfo
    if table.isNilOrEmpty(gradeInfo) then
        return
    end
    if table.isNilOrEmpty(self.m_allRewardList) then
        self.m_allRewardList = {}
        for _,v in ipairs(self.m_curData.otherRewardInfo) do
            if not table.findVar(self.m_allRewardList, v.rewardId) then
                table.insert(self.m_allRewardList, v.rewardId)
            end
        end
        for _,v in ipairs(gradeInfo) do
            if not table.findVar(self.m_allRewardList, v.rewardId) then
                table.insert(self.m_allRewardList, v.rewardId)
            end
        end
    end
    local otherRewardInfo = self.m_curData.otherRewardInfo
    table.sort(otherRewardInfo, function(a, b)
        return atoi(a.number) < atoi(b.number)
    end)
end

function FormationBuyMgr:reqRewards()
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

function FormationBuyMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function FormationBuyMgr:onGetRewardDetailBack(data,fromType)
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

function FormationBuyMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function FormationBuyMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function FormationBuyMgr:getUpdateViewEvent()
    local updateViewEvent = self.m_updateViewEvent
    if not updateViewEvent then
        updateViewEvent = utils.getEventClass():create()
        self.m_updateViewEvent = updateViewEvent
    end
    return updateViewEvent
end

function FormationBuyMgr:isResReady()
    CCLoadSprite:call("loadDynamicResourceByName", "commercial_face")
    CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainNew_face")
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("FormationBuy_face"))
end

function FormationBuyMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function FormationBuyMgr:getLocalData()
    local tabTextTbl = {}
    local tabTextStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "page_text")
    if not string.isNilOrEmpty(tabTextStr) then
        tabTextTbl = string.splitNSep(tabTextStr, "|;")
    end
    return tabTextTbl
end

function FormationBuyMgr:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(self:getControlKey()), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function FormationBuyMgr:setRedDotCount( count )
    if count then 
        self.m_redDotCount = count
        self:pushUpdateTipCountMsg()
        return
    end
    if not table.isNilOrEmpty(self.m_curData) then
        local gradeInfo = self.m_curData.gradeInfo
        local allCanReceive = table.findAll(gradeInfo, function(cur)
            return cur.isReceive == '0' and atoi(cur.nowGrade) >= atoi(cur.stageGrade)
        end)
        self.m_redDotCount = table.isNilOrEmpty(allCanReceive) and 0 or #allCanReceive
    end
end

function FormationBuyMgr:getRedDotCount()
    if self.m_redDotCount and self.m_redDotCount > 0 then
        return self.m_redDotCount
    end
    local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey(self:getActMakeKey(), 0)
    local timestamp = GlobalDataCtr.getTimeStamp()
    if lastMarkTime == 0 or timestamp > lastMarkTime then 
        return 1
    end
    return 0
end

function FormationBuyMgr:getKeyItemId()
    return self.m_curData and self.m_curData.keyItemId
end

function FormationBuyMgr:getIsBuyLibao()
    return self.m_curData and self.m_curData.isBuy == '1' and true or false
end

function FormationBuyMgr:getUnlockItemNum()
    if table.isNilOrEmpty(self.m_curData) then
        return 1
    end
    local gradeInfo = self.m_curData.gradeInfo
    local allReceive = table.findAll(gradeInfo, function(cur)
        return cur.isReceive == '1'
    end)
    return allReceive and #allReceive or 1
end

return FormationBuyMgr