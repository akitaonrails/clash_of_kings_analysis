-- @Author:fenghaibin 
-- @Date: 2020-08-18
-- @Description: 超级福利活动管理类

local superClass = require("game.controller.KpiActMgr")
local SuperBenefitsMgr = class("SuperBenefitsMgr", superClass)
local ExchangeShowType = "291"
local _instance = nil
function SuperBenefitsMgr.getInstance()
    if _instance == nil then
        _instance = SuperBenefitsMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SuperBenefitsMgr:ctor()
    superClass.ctor(self,"57564","SuperBenefits_face","super_welfare")
end

function SuperBenefitsMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function SuperBenefitsMgr:reqData( )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData  = tbl
        self:parseData()
        self:reqRewards()
        if self.rewardList then 
            self:getRefreshViewEvent():emit()
        end
    end)
end

function SuperBenefitsMgr:reqDrawRwd( callback )
    utils.requestServer("festivalview.reward",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData.num  = tbl.num
        local rewardId = tbl.rewardId
        local idx = table.findVar(self.m_allRewardList, rewardId)
        if idx then
            table.insertWithSort(self.m_receiveReward, rewardId, function(a,b)
                return atoi(a) < atoi(b)
            end)
        end
        if callback then
            callback(tbl)
        end
    end)
end

function SuperBenefitsMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    self.m_allRewardList = string.split(self.m_curData.rewardList,";")
    table.sort(self.m_allRewardList, function(a,b)
        return atoi(a) < atoi(b)
    end)
    self.m_receiveReward = string.split(self.m_curData.receiveReward,";")
    if not table.isNilOrEmpty(self.m_receiveReward) then
        table.sort(self.m_receiveReward, function(a,b)
            return atoi(a) < atoi(b)
        end)
    end

    local rewardAndWeights = string.splitNSep(self.m_curData.rewardAndWeights, '|;')
    self.m_rewardAndWeights = rewardAndWeights
end

function SuperBenefitsMgr:getRewardPower(rwdId)
    if table.isNilOrEmpty(self.m_rewardAndWeights) then
        return
    end
    local powData = table.find(self.m_rewardAndWeights, function(cur)
        return cur[1] == rwdId
    end)

    return powData[2]
end

function SuperBenefitsMgr:isHadReceive(rwdId)
    return table.contains(self.m_receiveReward, rwdId)
end

function SuperBenefitsMgr:getAllLibaoList()
    return LiBaoController.getInstance():getExchangeListByShowType(ExchangeShowType)
end

function SuperBenefitsMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_allRewardList) do
        if not self:getRewards( v ) then
            table.insertUnique(rewardIdList,v)
        end
    end
    if rewardIdList and self:getRewardRequester() then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function SuperBenefitsMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function SuperBenefitsMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getRefreshViewEvent():emit()
end

function SuperBenefitsMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function SuperBenefitsMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady(  ) then
            view = Drequire("game.activity.SuperBenefits.SuperBenefitsView"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function SuperBenefitsMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return SuperBenefitsMgr