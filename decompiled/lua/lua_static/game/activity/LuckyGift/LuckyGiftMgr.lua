-- @Author:fenghaibin 
-- @Date: 2021-07-22
-- @Description: 幸运之礼活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local LuckyGiftMgr = class("LuckyGiftMgr",superClass)

local _instance = nil
function LuckyGiftMgr.getInstance()
    if _instance == nil then
        _instance = LuckyGiftMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LuckyGiftMgr:ctor()
    superClass.ctor(self,"57628","LuckyGift_face","lucky_gift_activity")
end

function LuckyGiftMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function LuckyGiftMgr:reqData( )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if self.rewardList then
            self:getEvent('refreshViewEvent'):emit(self.m_curData)
        else
            self:reqRewards()
        end
        self:postRedCount()
    end)
end

function LuckyGiftMgr:reqRwdData( index )
    utils.requestServer("festivalview.reward",
    {{"activityId", CCString:create(self:getActId())},
    {"index", CCInteger:create(index)},},nil,function ( tbl )
        createTableFlyReward(tbl.rewardInfo)
        self:reqData()
    end)
end

function LuckyGiftMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    local infoArray = self.m_curData.infoArray
    if table.isNilOrEmpty(infoArray) then
        return
    end
    if table.isNilOrEmpty(self.m_allRewardList) then
        self.m_allRewardList = {}
        for _,v in ipairs(infoArray) do
            if v.type =='0' and not table.findVar(self.m_allRewardList, v.reward) then
                table.insert(self.m_allRewardList, v.reward)
            end
        end
    end
end

function LuckyGiftMgr:reqRewards()
    local rewardIdList = {}
    if not table.isNilOrEmpty(self.m_allRewardList) then
        for k,v in ipairs(self.m_allRewardList) do
            if not self:getRewards(v) then
                table.insertUnique(rewardIdList,v)
            end
        end
    end
    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function LuckyGiftMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function LuckyGiftMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getEvent('refreshViewEvent'):emit(self.m_curData)
end

function LuckyGiftMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function LuckyGiftMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function LuckyGiftMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.LuckyGift.LuckyGiftView"):create()
        PopupViewController:addPopupView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function LuckyGiftMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function LuckyGiftMgr:getCurIdx()
    if table.isNilOrEmpty(self.m_curData) then
        return 0
    end
    local infoArray = self.m_curData.infoArray
    if table.isNilOrEmpty(infoArray) then
        return 0
    end
    local info, curIdx = table.find(self.m_curData.infoArray, function(cur)
        return cur.isReward == '0'
    end)
    return table.isNilOrEmpty(info) and #self.m_curData.infoArray or curIdx
end

----------红点----------
function LuckyGiftMgr:isOpen( ... )
    if not CCCommonUtilsForLua:isFunOpenByKey(self.m_switchName) then
        return false
    end
    
    local obj = ActivityController:call("getActObj", self.m_actId)
    if obj then
        local sT = tonumber(obj:getProperty("startTime"))
        local eT = tonumber(obj:getProperty("endTime"))
        self.startTime = sT
        self.endTime = eT
        local nowtime = getWorldTime()
        if nowtime >= sT  and nowtime < eT then
           return true
        end
    end
   
    return false
end

function LuckyGiftMgr:getRedDotCount()
    if not self:isOpen() then
       return 0
    end

    if table.isNilOrEmpty(self.m_curData) then 
        self:reqData()
        return 0 
    end

    if table.isNilOrEmpty(self.m_curData.infoArray) then
        return 0
    end

    for i,v in ipairs(self.m_curData.infoArray) do
        if v.type == "0" then
            if v.isReward == "0" then return 1 end
        elseif v.type == "1" then
            if v.isReward == "0" then return 0 end
        end
    end

    return 0
end

function LuckyGiftMgr:postRedCount()
    local ctlType = self:getActControlType()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId, true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):removeDot(self.m_actId)
    end
end

return LuckyGiftMgr
