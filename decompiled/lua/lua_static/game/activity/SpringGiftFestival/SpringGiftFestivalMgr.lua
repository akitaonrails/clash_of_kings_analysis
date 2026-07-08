-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 信息管理类

local superClass = require("game.controller.KpiActMgr")
local SpringGiftFestivalMgr = class("SpringGiftFestivalMgr",superClass)

local _instance = nil
function SpringGiftFestivalMgr.getInstance()
    if _instance == nil then
        _instance = SpringGiftFestivalMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

local CHOOSE_NUM = 3
function SpringGiftFestivalMgr:ctor()
    superClass.ctor(self,"57597","SpringGiftFestival_face","new_year_goods")
end

function SpringGiftFestivalMgr:getInitViewEventEvent()
    local initViewEvent = self.m_initViewEvent
    if not initViewEvent then
        initViewEvent = utils.getEventClass():create()
        self.m_initViewEvent = initViewEvent
    end
    return initViewEvent
end

function SpringGiftFestivalMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function SpringGiftFestivalMgr:getRefreshOptionEvent()
    local refreshOptionEvent = self.m_refreshOptionEvent
    if not refreshOptionEvent then
        refreshOptionEvent = utils.getEventClass():create()
        self.m_refreshOptionEvent = refreshOptionEvent
    end
    return refreshOptionEvent
end

function SpringGiftFestivalMgr:reqData( isRefresh )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if isRefresh then
            self:getRefreshViewEvent():emit(tbl)
        else
            self:getInitViewEventEvent():emit(tbl)
        end
    end)
end

function SpringGiftFestivalMgr:reqResetData( exchangeId, itemIds )
    utils.requestServer("festivalview.reset",
    {{"activityId", CCString:create(self:getActId())},
    {"giftId", CCString:create(exchangeId)},
    {"itemIds", CCString:create(itemIds)},},nil,function ( tbl )
        local result = tbl.result
        if string.isNilOrEmpty(result) or result=='0' then
            -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("682116"))
        else
            self:getRefreshOptionEvent():emit()
        end
    end)
end

function SpringGiftFestivalMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end 
    local info = self.m_curData.info
    if not table.isNilOrEmpty(info) then
        table.sort(info, function(a, b)
            return atoi(a.gear) < atoi(b.gear)
        end)
    end
end

function SpringGiftFestivalMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady(  ) then
            view = Drequire("game.activity.SpringGiftFestival.SpringGiftFestivalView"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function SpringGiftFestivalMgr:getLocalData( )
    local tabTextTbl = {}
    local tabTextStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "page_text")
    if not string.isNilOrEmpty(tabTextStr) then
        local text_tbl = string.split(tabTextStr, "|")
        for k,v in ipairs(text_tbl) do
            tabTextTbl[k] = v
        end
    end
    return tabTextTbl
end

function SpringGiftFestivalMgr:getChooseNum()
    return CHOOSE_NUM
end

function SpringGiftFestivalMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return SpringGiftFestivalMgr
