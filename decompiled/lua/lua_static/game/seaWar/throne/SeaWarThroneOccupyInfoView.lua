-- 新海域王座占领信息view
local SeaWarThroneOccupyInfoView = class("SeaWarThroneOccupyInfoView", function()
        return PopupBaseView:create()
    end
)
SeaWarThroneOccupyInfoView.__index = SeaWarThroneOccupyInfoView

function SeaWarThroneOccupyInfoView:create(params)
    local view = SeaWarThroneOccupyInfoView.new()
    Drequire("game.seaWar.throne.SeaWarThroneOccupyInfoView_ui"):create(view)
    if view:initView(params) then
        return view
    else
        return nil
    end
end

function SeaWarThroneOccupyInfoView:initView(params)
    local function TouchEvent(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.ui.m_titleLabel:setString(getLang("9200806"))
    self.ui.m_titleLabel1:setString(getLang("112127"))
    self.ui.m_titleLabel2:setString(getLang("133114"))
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    self.params = params
    self:updateInfo()
    self.swCtrl:reqThroneOccupyInfo()
    
    return true
end

function SeaWarThroneOccupyInfoView:setView(tbl)
    local dataTbl = tbl.rank or {}
    self.ui:setTableViewDataSource("m_listTableView", dataTbl)
end

function SeaWarThroneOccupyInfoView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function SeaWarThroneOccupyInfoView:onTouchMoved(x, y)
end

function SeaWarThroneOccupyInfoView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) and not self.onTouch then
        self:onCloseButtonClick()
    end
end

function SeaWarThroneOccupyInfoView:updateInfo()
    local now = GlobalData:call("getTimeStamp")
    if atoi(self.params.et) > 0 and atoi(self.params.et) > 0 then
        if now < atoi(self.params.st) then
            self.ui.m_titleTime1:setString(getLang("110072"))
            local leftTime = math.max(0, atoi(self.params.st) - now)
            self.ui.m_titleTime2:setString(CC_SECTOA(leftTime))
        elseif now >= atoi(self.params.et) then
            self.ui.m_titleTime1:setString(getLang("138389"))
            self.ui.m_titleTime2:setString("")
        else
            self.ui.m_titleTime1:setString(getLang("110071"))
            local leftTime = math.max(0, atoi(self.params.et) - now)
            self.ui.m_titleTime2:setString(CC_SECTOA(leftTime))
        end
    else
        self.ui.m_titleTime1:setString(getLang("115359"))
        self.ui.m_titleTime2:setString("")
    end
end

function SeaWarThroneOccupyInfoView:onEnter()
    -- registerScriptObserver(self, self.setView, "MsgUpdateSW_ThroneOccupyInfo")
    gNotifierCenter:listen("MsgUpdateSW_ThroneOccupyInfo", self.setView, self)
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateInfo(dt) end, 1, false))   
end

function SeaWarThroneOccupyInfoView:onExit()
    gNotifierCenter:ignoreScope(self)
    -- unregisterScriptObserver(self, "MsgUpdateSW_ThroneOccupyInfo")
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function SeaWarThroneOccupyInfoView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
    local scene = WorldMapView:call("instance")
    if nil ~= scene then
        scene:call("resetClickState")
    end
end

return SeaWarThroneOccupyInfoView
