-- @Author:fenghaibin 
-- @Date: 2021-05-14
-- @Description: 周年庆礼包双倍活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local LibaoMultipleMgr = class("LibaoMultipleMgr",superClass)

local _instance = nil
function LibaoMultipleMgr.getInstance()
    if _instance == nil then
        _instance = LibaoMultipleMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LibaoMultipleMgr:ctor()
    superClass.ctor(self,"57615","LibaoMultiple_face","double_exchange")
end

function LibaoMultipleMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
end

function LibaoMultipleMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end
-- status(int) 激活状态 0未激活 1已激活 2，已购买
function LibaoMultipleMgr:reqData( )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:getEvent('onDataBackEvent'):emit(self.m_curData)
    end)
end

function LibaoMultipleMgr:reqSetData( )
    utils.requestServer("festivalview.reward",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function LibaoMultipleMgr:setMultipleStatus( status )
    if table.isNilOrEmpty(self.m_curData) or string.isNilOrEmpty(status) then
        return
    end
    self.m_curData.status = status
end

function LibaoMultipleMgr:isStatusActive()
    if not ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
    or table.isNilOrEmpty(self.m_curData) then
        return false
    end
    return self.m_curData.status == '1'
end

function LibaoMultipleMgr:getMultiple()
    return 2
end

function LibaoMultipleMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.LibaoMultiple.LibaoMultipleView"):create()
        PopupViewController:addPopupView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function LibaoMultipleMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return LibaoMultipleMgr
