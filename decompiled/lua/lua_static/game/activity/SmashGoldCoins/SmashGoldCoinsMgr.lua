-- @Author:fenghaibin 
-- @Date: 2022-02-14
-- @Description: 砸金币活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local SmashGoldCoinsMgr = class("SmashGoldCoinsMgr",superClass)

local _instance = nil
function SmashGoldCoinsMgr.getInstance()
    if _instance == nil then
        _instance = SmashGoldCoinsMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SmashGoldCoinsMgr:ctor()
    superClass.ctor(self,"57665","SmashGoldCoins_face","push_coin")
end

function SmashGoldCoinsMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function SmashGoldCoinsMgr:reqData( )
    utils.requestServer("push_coin.ui",nil,nil,function ( tbl )
        self.m_curData = tbl
        self:getEvent('refreshViewEvent'):emit(tbl)
    end)
end

function SmashGoldCoinsMgr:reqPush( num )
    utils.requestServer("push_coin.push",
    {{"num", CCInteger:create(num)}},nil,function ( tbl )
        local oriTimes = atoi(self.m_curData.freeTimes)
        if oriTimes > 0 and num == 1 then
            self.m_curData.freeTimes = tostring(oriTimes-1)
        end
        self:getEvent('pushCoinsBack'):emit(tbl)
    end)
end

function SmashGoldCoinsMgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or nil
end

function SmashGoldCoinsMgr:showView(  )
    if not self:isOpen() then
		return
	end
    if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
    if self:isResReady(  ) then
        local view = Drequire("game.activity.SmashGoldCoins.SmashGoldCoinsView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function SmashGoldCoinsMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function SmashGoldCoinsMgr:checkCanFreePush()
    if table.isNilOrEmpty(self.m_curData) then
        return false
    end
    return atoi(self.m_curData.freeTimes) > 0
end

return SmashGoldCoinsMgr
