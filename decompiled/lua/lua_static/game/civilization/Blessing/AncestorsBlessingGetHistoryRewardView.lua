-- 先祖赐福每日赐福奖励找回
local AncestorsBlessingGetHistoryRewardView = class("AncestorsBlessingGetHistoryRewardView",
	function()
		return PopupBaseView:create()
	end
)

function AncestorsBlessingGetHistoryRewardView:create()
	local view = AncestorsBlessingGetHistoryRewardView.new()
	Drequire("game.civilization.Blessing.AncestorsBlessingGetHistoryRewardView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
	return nil
end

function AncestorsBlessingGetHistoryRewardView:initView()
	self.abCtrl = require("game.civilization.Blessing.AncestorsBlessingController").getInstance()
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self:updateView()

	return true
end

function AncestorsBlessingGetHistoryRewardView:updateView()
	self.ui.m_lblCost:setString(getLang("624946", CC_CMDITOA(atoi(self.abCtrl.returnData.dailyNum))))
	self.m_rewardData = self.abCtrl.returnData.data
	if self.ui.m_listTableView and self.offset ~= nil then
		self.offset = self.ui.m_listTableView:getContentOffset()
	end

	self.ui:setTableViewDataSource("m_listTableView", self.m_rewardData)
    
	if self.offset then
		self.ui.m_listTableView:setContentOffset(self.offset)
	else
		self.offset = self.ui.m_listTableView:getContentOffset()
	end
end

function AncestorsBlessingGetHistoryRewardView:onEnter( )
	registerScriptObserver(self, self.updateView, "MsgAncestorsBlessingUpdateGetHistoryRewardView")
end

function AncestorsBlessingGetHistoryRewardView:onExit( )
	unregisterScriptObserver(self, "MsgAncestorsBlessingUpdateGetHistoryRewardView")
end

function AncestorsBlessingGetHistoryRewardView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AncestorsBlessingGetHistoryRewardView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AncestorsBlessingGetHistoryRewardView:onClickBtnClose()
	self:call("closeSelf")
end

return AncestorsBlessingGetHistoryRewardView