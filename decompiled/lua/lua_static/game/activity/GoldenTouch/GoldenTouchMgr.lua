-- @Author:fenghaibin 
-- @Date: 2021-03-25
-- @Description: 点石成金 信息管理类


local superClass = require("game.controller.KpiActMgr")
local GoldenTouchMgr = class("GoldenTouchMgr",superClass)

local _instance = nil
function GoldenTouchMgr.getInstance()
    if _instance == nil then
        _instance = GoldenTouchMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

local CHOOSE_NUM = 4
function GoldenTouchMgr:ctor()
    superClass.ctor(self,"57606","GoldenTouch_face","goods_recycle")
end

function GoldenTouchMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

-- 抽取页协议
function GoldenTouchMgr:reqExtractInfo( )
    utils.requestServer("goodsRecycle.extractInfo",nil,nil,function ( tbl )
        self.m_curData = self.m_curData or {}
        self.m_curData.extractInfo = tbl
        self:getEvent('refreshDrawView'):emit(tbl)
    end)
end

-- 回收页协议
function GoldenTouchMgr:reqRecycleInfo( )
    utils.requestServer("goodsRecycle.recycleInfo",nil,nil,function ( tbl )
        self.m_curData = self.m_curData or {}
        self.m_curData.recycleInfo = tbl
        self:getEvent('refreshRecycleView'):emit(tbl)
    end)
end

--选择自定义抽取的道具
function GoldenTouchMgr:reqChooseOwn( itemId )
    utils.requestServer("goodsRecycle.chooseOwnConfig",
    {{"itemId", CCString:create(itemId)}},nil,function ( tbl )
        if tbl.isChoose == '1' then
            local extractInfo = self.m_curData.extractInfo
            extractInfo.myExtractItemId = itemId
            self:getEvent('refreshDrawView'):emit(extractInfo, true)
        end
    end)
end

--抽取道具
function GoldenTouchMgr:reqDrawExtract( dawNum )
    utils.requestServer("goodsRecycle.extract",
    {{"num", CCInteger:create(dawNum)}},nil,function ( tbl )
        self:showReturnItems(tbl)
        local extractInfo = self.m_curData.extractInfo
        local consumeGrade = extractInfo.consumeGrade
        local curGrade = atoi(extractInfo.totalGrade) - dawNum * atoi(consumeGrade)
        extractInfo.totalGrade = tostring(curGrade)
        self:getEvent('refreshGrade'):emit(extractInfo)

        local recycleInfo = self.m_curData.recycleInfo
        if not table.isNilOrEmpty(recycleInfo) then
            self:getEvent('refreshRecycleView'):emit(recycleInfo)
        end
    end)
end

--回收道具
function GoldenTouchMgr:reqRecycle( recycleItems )
    utils.requestServer("goodsRecycle.recycle",
    {{"recycleItem", CCString:create(recycleItems)}},nil,function ( tbl )
        local recycleInfo = self.m_curData.recycleInfo
        recycleInfo.nowGrade = tbl.nowGrade
        self:getEvent('refreshRecycleView'):emit(recycleInfo)
        self:reqExtractInfo()
    end)
end

function GoldenTouchMgr:showView()
	if self:isActivityOpen() then
        local view = Drequire("game.activity.GoldenTouch.GoldenTouchView"):create()
        PopupViewController:addPopupInView(view)
    end
end

function GoldenTouchMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function GoldenTouchMgr:isActivityOpen(  )
    if not isCrossServerNow() and self:isOpen() and self:isResReady() then 
        local obj = ActivityController:call("getActObj", self:getActId())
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
    end
    return false
end

function GoldenTouchMgr:getItemCount(itemId)
    local _,info1 = utils.getItemNameByItemId(itemId)
    return info1 and info1:call("getCNT") or 0
end

function GoldenTouchMgr:showReturnItems(tbl)
    local arrayRet = CCArray:create()
    local rewardArray = {}
    if not table.isNilOrEmpty(tbl.itemArr) then
        for _,v in ipairs(tbl.itemArr) do
            local t = {}
            t.type = "7" -- R_GOODS
            t.value = v
            t.value.rewardAdd = v.addCount
            t.value.itemId = v.id
            local cnt = self:getItemCount(v.id) + tonumber(v.addCount)
            t.value.count = tostring(cnt)
            table.insert(rewardArray, t)
        end
    end
    createTableFlyReward(rewardArray)
end

return GoldenTouchMgr