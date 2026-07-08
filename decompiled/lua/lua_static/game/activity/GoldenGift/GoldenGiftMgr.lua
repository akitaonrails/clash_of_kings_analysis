-- @Author:fenghaibin 
-- @Date: 2021-05-26
-- @Description: 金币献宝活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local GoldenGiftMgr = class("GoldenGiftMgr",superClass)

local _instance = nil
function GoldenGiftMgr.getInstance()
    if _instance == nil then
        _instance = GoldenGiftMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function GoldenGiftMgr:ctor()
    superClass.ctor(self,"57612","GoldenGift_face","gold_treasure")
end

function GoldenGiftMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
    self.m_localBoxData = nil
end

function GoldenGiftMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function GoldenGiftMgr:reqData( )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if table.isNilOrEmpty(self.rewardList) then
            self:reqRewards()
        else
            self:getEvent('refreshView'):emit(self.m_curData)
        end
    end)
end

function GoldenGiftMgr:reqDrawRwd( callback, draw_all )
    utils.requestServer("festivalview.reward",
    {{"activityId", CCString:create(self:getActId())},
    {"rewardAll", CCBool:create(draw_all)},},nil,function ( tbl )
        local rwdArr = luaToArray(tbl.rewardArray)
        local rwdInfo = RewardController:call("retReward", rwdArr)
        tbl.rwdInfo = rwdInfo
        CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)

        local itemArray = self.m_curData.itemArray
        local rwdIdTbl = string.split(tbl.rewardId, ';')
        if not table.isNilOrEmpty(rwdIdTbl) then
            for _,rewardId in ipairs(rwdIdTbl) do
                local info = table.find(itemArray, function(cur)
                    return cur.reward == rewardId
                end)
                if info then
                    info.status = '1'
                end
            end
            if callback then
                tbl.rwdIdTbl = rwdIdTbl
                callback(tbl)
            end
        end
    end)
end

function GoldenGiftMgr:resetReward( )
    utils.requestServer("festivalview.reset",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData.reset = tbl.reset
        self.m_curData.itemArray = tbl.itemArray
        self:getEvent('refreshView'):emit(self.m_curData)
    end)
end

function GoldenGiftMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.GoldenGift.GoldenGiftView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function GoldenGiftMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function GoldenGiftMgr:parseData()
    local generalItem = self.m_curData.generalItem
    local highItem = self.m_curData.highItem
    if not string.isNilOrEmpty(generalItem) 
    and not string.isNilOrEmpty(highItem) then
        self.m_allRewardList = {}
        local generalItemTbl = string.split(generalItem, ';')
        for k,v in ipairs(generalItemTbl) do
            table.insert(self.m_allRewardList, v)
        end
        self.m_generalItemTbl = generalItemTbl

        local highItemTbl = string.split(highItem, ';')
        for k,v in ipairs(highItemTbl) do
            table.insert(self.m_allRewardList, v)
        end
        self.m_highItemTbl = highItemTbl
    end
end

function GoldenGiftMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_allRewardList) do
        if not self:getRewards(v) then
            table.insertUnique(rewardIdList,v)
        end
    end
    if not table.isNilOrEmpty(rewardIdList) then
        self:getRewardRequester():startReqIds(rewardIdList)
    else
        self:getEvent('refreshView'):emit(self.m_curData)
    end
end

function GoldenGiftMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function GoldenGiftMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getEvent('refreshView'):emit(self.m_curData)
end

function GoldenGiftMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function GoldenGiftMgr:getItemInfoByRwdId(rwdId)
    local itemArray = self.m_curData.itemArray
    if not table.isNilOrEmpty(itemArray) then
        return table.find(itemArray, function(cur)
            return cur.reward == rwdId
        end)
    end
    return nil
end

function GoldenGiftMgr:isHadReceive(rwdId)
    local info = self:getItemInfoByRwdId(rwdId)
    return info and info.status == '1' or false
end

function GoldenGiftMgr:isRwdRare(rwdId)
    local info = self:getItemInfoByRwdId(rwdId)
    return info and info.isRare == '1' and info.index or nil
end

function GoldenGiftMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function GoldenGiftMgr:checkCanReset()
    local itemArray = self.m_curData.itemArray
    local info = table.find(itemArray, function (cur)
        return cur.isRare == '1' and cur.status == '0'
    end)
    return not info
end

function GoldenGiftMgr:checkAllDraw()
    local itemArray = self.m_curData.itemArray
    local info = table.find(itemArray, function (cur)
        return cur.status == '0'
    end)
    return not info
end

return GoldenGiftMgr
