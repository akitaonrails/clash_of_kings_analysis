-- 个人贡献奖励列表
local AllianceDuelPersonalRewardView = class("AllianceDuelPersonalRewardView",
	function()
		return PopupBaseView:create()
	end
)

function AllianceDuelPersonalRewardView:create()
	local view = AllianceDuelPersonalRewardView.new()
	Drequire("game.AllianceDuel.AllianceDuelPersonalRewardView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function AllianceDuelPersonalRewardView:initView()
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.m_rewardData = self.adCtrl:getPersonalRewardTable()
	self.ui:setTableViewDataSource("m_listTableView", self.m_rewardData)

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

	return true
end

function AllianceDuelPersonalRewardView:onEnter( )

end

function AllianceDuelPersonalRewardView:onExit( )
	
end

function AllianceDuelPersonalRewardView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AllianceDuelPersonalRewardView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function AllianceDuelPersonalRewardView:onCloseButtonClick()
	self:call("closeSelf")
end

return AllianceDuelPersonalRewardView