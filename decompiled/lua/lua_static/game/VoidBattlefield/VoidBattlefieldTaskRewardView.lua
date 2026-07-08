
local VoidBattlefieldTaskRewardView = class("VoidBattlefieldTaskRewardView",
	function() 
		return PopupBaseView:create() 
	end
)
VoidBattlefieldTaskRewardView.__index = VoidBattlefieldTaskRewardView

function VoidBattlefieldTaskRewardView:create(params)
    local view = VoidBattlefieldTaskRewardView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldTaskRewardView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldTaskRewardView:initView(params)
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

	if params.rewardStatus == "0" then --未完成
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("140554"))
		self.ui.m_okBtn:setEnabled(false)
	elseif params.rewardStatus == "1" then --可领取
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("140555"))
		self.ui.m_okBtn:setEnabled(true)
	elseif params.rewardStatus == "2" then --已领取
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("140556"))
		self.ui.m_okBtn:setEnabled(false)
	elseif params.rewardStatus == "3" then --休战期可领取
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("4514132"))
		self.ui.m_okBtn:setEnabled(false)
	else 
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("140554"))
		self.ui.m_okBtn:setEnabled(false)
	end

	self.ui.m_titleTTF:setString(getLang("3200051"))
	self.ui.m_msgLabel:setString(getLang("4514131"))
	
	-- 获取奖励数据
	self.m_requestedRewardId = params.rewardId
	local reward = GlobalData:call("getCachedRewardData", self.m_requestedRewardId)
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		GlobalData:call("requestRewardData", self.m_requestedRewardId)
	end
	return true
end

function VoidBattlefieldTaskRewardView:onOkClick()
	local VoidBattlefieldTaskGetrewardCmd = Drequire("game.command.VoidBattlefieldTaskGetrewardCmd")
	local cmd = VoidBattlefieldTaskGetrewardCmd.create(self.m_requestedRewardId)
    cmd:send()
	self:doCloseAction()
end

function VoidBattlefieldTaskRewardView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

function VoidBattlefieldTaskRewardView:onEnter()
	registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
end

function VoidBattlefieldTaskRewardView:onExit()
	unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function VoidBattlefieldTaskRewardView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function VoidBattlefieldTaskRewardView:onTouchMoved(x, y)

end

function VoidBattlefieldTaskRewardView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.ui.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

function VoidBattlefieldTaskRewardView:onCloseButtonClick()
	self:doCloseAction()
end

function VoidBattlefieldTaskRewardView:refreshData()
    local rwd = GlobalData:call("getCachedRewardData", self.m_requestedRewardId)
	local rewardData = arrayToLuaTable(rwd)
	self.m_data = rewardData
    self.ui:setTableViewDataSource("m_listTableView", self.m_data)
	local offset = nil
	if self.ui.m_listTableView then
		offset = self.ui.m_listTableView:getContentOffset()
	end
	if offset then
		self.ui.m_listTableView:setContentOffset(offset)
	end
end

return VoidBattlefieldTaskRewardView