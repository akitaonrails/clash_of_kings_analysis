-- @Author:fenghaibin 
-- @Date: 2021-11-03
-- @Description: 翻倍活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local FlopGiftMgr = class("FlopGiftMgr",superClass)

local _instance = nil
function FlopGiftMgr.getInstance()
    if _instance == nil then
        _instance = FlopGiftMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function FlopGiftMgr:ctor()
    superClass.ctor(self,"57647","FlopGift_face","more_multiple_gift")
end

function FlopGiftMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function FlopGiftMgr:reqData( )
    utils.requestServer("more_multiple_gift.ui",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if self.rewardList then
            self:getEvent('updateView'):emit(self.m_curData)
        else
            self:reqRewards()
        end
    end)
end

function FlopGiftMgr:reqSelectReward( idx, reward_id )
    local idx_reward = table.concat({idx, ';', reward_id})
    utils.requestServer("more_multiple_gift.select",
    {{"reward", CCString:create(idx_reward)}},nil,function ( tbl )
        self.m_curData.rewardPool = tbl.rewardPool
        self.m_curData.selectedArray = tbl.selectedArray
        self:parseData()
        self:getEvent('updateView'):emit(self.m_curData)
    end)
end

function FlopGiftMgr:reqRadom( index )
    utils.requestServer("more_multiple_gift.random_multiple_num",
    {{"index", CCInteger:create(index)}},nil,function ( tbl )
        self.m_curData.multipleNumArray = tbl.multipleNumArray
        self:parseData()
        self:getEvent('resetRandom'):emit({ idx = index, data = self.m_curData })
    end)
end

function FlopGiftMgr:reqBuyReward( )
    utils.requestServer("more_multiple_gift.buy_reward",nil,nil,function ( tbl )
        createTableFlyReward(tbl.rewardArr)
        self.m_curData.multipleNumArray = tbl.multipleNumArray
        self.m_curData.selectedArray = tbl.selectedArray
        self.m_curData.rewardPool = tbl.rewardPool
        self.m_curData.hasReward = '1'
        self:parseData()
        self:getEvent('resetRandom'):emit({ idx = 0, data = self.m_curData })
    end)
end

function FlopGiftMgr:reqOneKeyRadom( )
    utils.requestServer("more_multiple_gift.one_key_refresh",nil,nil,function ( tbl )
        self.m_curData.multipleNumArray = tbl.multipleNumArray
        self:parseData()
        self:getEvent('oneKeyRandomEvent'):emit(self.m_curData)
    end)
end

function FlopGiftMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end

    self:reSortDataByIndex(self.m_curData.multipleNumArray)
    self:reSortDataByIndex(self.m_curData.selectedArray)

    table.sort(self.m_curData.rewardPool, function(a, b)
        return atoi(a.rewardId) < atoi(b.rewardId)
    end)

    local allRewardList = self.m_allRewardList or {}
    if table.isNilOrEmpty(allRewardList) then
        local rewardPool = self.m_curData.rewardPool
        for k,v in ipairs(rewardPool) do
            if not table.findVar(allRewardList, v.rewardId) then
                table.insert(allRewardList, v.rewardId)
            end
        end
    end
    self.m_allRewardList = allRewardList
end

function FlopGiftMgr:reSortDataByIndex(data)
    table.sort(data, function(a, b)
        return atoi(a.index) < atoi(b.index)
    end)
end

function FlopGiftMgr:reqRewards()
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

function FlopGiftMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function FlopGiftMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getEvent('updateView'):emit(self.m_curData)
end

function FlopGiftMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function FlopGiftMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function FlopGiftMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.FlopGift.FlopGiftView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function FlopGiftMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function FlopGiftMgr:getLocalData(  )
    local tabTextTbl = {}
    local tabTextStr = luaXmlController:getPropByIdGroup("activity_panel", self:getActId(), "page_text")
    if not string.isNilOrEmpty(tabTextStr) then
        local text_tbl = string.split(tabTextStr, "|")
        for k,v in ipairs(text_tbl) do
            tabTextTbl[k] = v
        end
    end
    return tabTextTbl, self:getActId()
end

function FlopGiftMgr:getTicketId()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    return self.m_curData.costItem
end

function FlopGiftMgr:checkAllRewardSelect()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    local notSelect = table.find(self.m_curData.selectedArray, function(cur)
        return cur.rewardId == '-1'
    end)
    if not table.isNilOrEmpty(notSelect) then
        return false
    end

    for k,v in ipairs(self.m_curData.selectedArray) do
        local selectInfo = self:getSelectRewardPool(v.rewardId)
        if selectInfo.limit ~='-1' and atoi(selectInfo.limit) <= atoi(selectInfo.buyNum) then
            return false
        end
    end
    return true
end

function FlopGiftMgr:getAllMultipleBuyIndex(index)
    local allMultiple = 0
    local selectNum = 0
    if index > 0 then
        local startIdx = 3 * (index - 1) + 1
        local endIdx = 3 * index
        for i = startIdx, endIdx do
            local multipleData = self.m_curData.multipleNumArray[i]
            if multipleData.num ~= '-1' then
                allMultiple = allMultiple + atoi(multipleData.num)
                selectNum = selectNum + 1
            end
        end
    end
    return (allMultiple > 0 and allMultiple or 1), selectNum
end

function FlopGiftMgr:getSelectRewardPool( reward_id )
    local rewardPool = self.m_curData.rewardPool
    local selectInfo = table.find(rewardPool, function(cur)
        return cur.rewardId == reward_id
    end)
    return selectInfo or {}
end

function FlopGiftMgr:checkCanOneKeyFlop()
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    local multipleNumArray = self.m_curData.multipleNumArray
    local notFlopInfo = table.find(multipleNumArray, function(cur)
        return cur.num == '-1'
    end)
    return self.m_curData.hasReward == '1' and not table.isNilOrEmpty(notFlopInfo) 
end

function FlopGiftMgr:getSpecialNum()
    -- 每列相加超过特定值显示效果
    local num = 5
    if table.isNilOrEmpty(self.m_curData) then
        return 5
    end
    num = tonumber(self.m_curData.specialNum or num)
    return num
end

return FlopGiftMgr
