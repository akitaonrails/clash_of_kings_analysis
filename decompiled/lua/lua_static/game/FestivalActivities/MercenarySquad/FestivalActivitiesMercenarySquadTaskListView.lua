
-- 接力任务列表
local FestivalActivitiesMercenarySquadTaskListView = class("FestivalActivitiesMercenarySquadTaskListView",
	function() 
		return PopupBaseView:create() 
	end
)
FestivalActivitiesMercenarySquadTaskListView.__index = FestivalActivitiesMercenarySquadTaskListView

function FestivalActivitiesMercenarySquadTaskListView:create(params)
    local view = FestivalActivitiesMercenarySquadTaskListView.new()
    Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTaskListView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function FestivalActivitiesMercenarySquadTaskListView:initView(params)
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
	self.msCtrl:requestData("linkHis", {})
	return true
end

function FestivalActivitiesMercenarySquadTaskListView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

function FestivalActivitiesMercenarySquadTaskListView:onEnter()
	registerScriptObserver(self, self.refreshData, "MsgMercenarySquadLinkHisCommand")
end

function FestivalActivitiesMercenarySquadTaskListView:onExit()
	unregisterScriptObserver(self, "MsgMercenarySquadLinkHisCommand")
end

function FestivalActivitiesMercenarySquadTaskListView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function FestivalActivitiesMercenarySquadTaskListView:onTouchMoved(x, y)

end

function FestivalActivitiesMercenarySquadTaskListView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

function FestivalActivitiesMercenarySquadTaskListView:onCloseButtonClick()
	self:doCloseAction()
end

function FestivalActivitiesMercenarySquadTaskListView:refreshData(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "FestivalActivitiesMercenarySquadTaskListView:refreshData", 10)
	if tbl.hisAry then
		self.ui:setTableViewDataSource("m_listTableView", tbl.hisAry)
		local offset = nil
		if self.ui.m_listTableView then
			offset = self.ui.m_listTableView:getContentOffset()
		end
		if offset then
			self.ui.m_listTableView:setContentOffset(offset)
		end
	end
end

return FestivalActivitiesMercenarySquadTaskListView