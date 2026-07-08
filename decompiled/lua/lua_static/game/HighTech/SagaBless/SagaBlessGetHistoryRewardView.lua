-- 贤者赐福每日赐福奖励找回
local SagaBlessGetHistoryRewardView = class("SagaBlessGetHistoryRewardView",
	function()
		return PopupBaseView:create()
	end
)

function SagaBlessGetHistoryRewardView:create()
	local view = SagaBlessGetHistoryRewardView.new()
	Drequire("game.civilization.Blessing.AncestorsBlessingGetHistoryRewardView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
	return nil
end

function SagaBlessGetHistoryRewardView:initView()
	self.sbCtrl = require("game.HighTech.SagaBless.SagaBlessController").getInstance()
	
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

function SagaBlessGetHistoryRewardView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
	TableViewSmoker:createView(self.ui, "m_listTableView", "game.HighTech.SagaBless.SagaBlessGetHistoryRewardCell", 1, 5, "AncestorsBlessingGetHistoryRewardCell")
end

function SagaBlessGetHistoryRewardView:updateView()
	self.ui.m_lblCost:setString(getLang("624946", CC_CMDITOA(atoi(self.sbCtrl.returnData.dailyNum))))
	self.m_rewardData = self.sbCtrl.returnData.data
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

function SagaBlessGetHistoryRewardView:onEnter( )
	registerScriptObserver(self, self.updateView, "MsgSagaBlessUpdateGetHistoryRewardView")
end

function SagaBlessGetHistoryRewardView:onExit( )
	unregisterScriptObserver(self, "MsgSagaBlessUpdateGetHistoryRewardView")
end

function SagaBlessGetHistoryRewardView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SagaBlessGetHistoryRewardView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SagaBlessGetHistoryRewardView:onClickBtnClose()
	self:call("closeSelf")
end

return SagaBlessGetHistoryRewardView