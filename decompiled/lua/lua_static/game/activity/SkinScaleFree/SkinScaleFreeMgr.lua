-- @Author:fenghaibin 
-- @Date: 2021-08-26
-- @Description: 免费装扮自定义活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local SkinScaleFreeMgr = class("SkinScaleFreeMgr",superClass)

local _instance = nil
function SkinScaleFreeMgr.getInstance()
    if _instance == nil then
        _instance = SkinScaleFreeMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SkinScaleFreeMgr:ctor()
    superClass.ctor(self,"57636","SkinScaleFree_face","free_skin_scale")
end

function SkinScaleFreeMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function SkinScaleFreeMgr:reqData( )
    utils.requestServer("freeSkinScale.data",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function SkinScaleFreeMgr:reqGetAnswer( answerStr )
    utils.requestServer("freeSkinScale.faq",
    {{"answer", CCString:create(answerStr)}},nil,function ( tbl )
        self.m_curData.faq = tbl.faq
        if not string.isNilOrEmpty(tbl.faq) then
            self.m_curData.canFAQ = '1'
        end
        self:getEvent('refreshViewEvent'):emit(self.m_curData)
    end)
end

function SkinScaleFreeMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function SkinScaleFreeMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        if self:checkInFreeTime() then
            local view = Drequire("game.activity.SkinScaleFree.SkinScaleFreeView"):create()
            PopupViewController:addPopupInView(view)
        else
            local view = Drequire("game.activity.SkinScaleFree.SkinScaleFreeQust"):create()
            PopupViewController:addPopupInView(view)
        end
    else
        self:getResNoticer():showNotice()
    end
end

function SkinScaleFreeMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function SkinScaleFreeMgr:checkInFreeTime()
    if table.isNilOrEmpty(self.m_curData) then
        return false
    end
    local freeTime = atoi(self.m_curData.fpe) / 1000
    return freeTime > atoi(getTimeStamp()), freeTime
end

return SkinScaleFreeMgr
