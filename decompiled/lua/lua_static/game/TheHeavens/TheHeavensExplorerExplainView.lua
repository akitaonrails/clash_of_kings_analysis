-- 天空之境探索收益说明view

local TheHeavensExplorerExplainView = class("TheHeavensExplorerExplainView",
	function()
		return PopupBaseView:create()
	end
)

function TheHeavensExplorerExplainView:create()
	local view = TheHeavensExplorerExplainView.new()
	Drequire("game.TheHeavens.TheHeavensExplorerExplainView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function TheHeavensExplorerExplainView:initView()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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
	self:addRuleContent()
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.levelData = self.thCtrl.levelData or {}
	local sourceData = {}
	for k, v in ipairs(self.levelData) do
		if v.item_unlock ~= "" then
			table.insert( sourceData, #sourceData+1, v)
		end
 	end
	self.ui:setTableViewDataSource("m_listTableView2", sourceData)
	return true
end

function TheHeavensExplorerExplainView:addRuleContent()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_infoList1:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_infoList1:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang("52027162"), "Helvetica", 22, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function TheHeavensExplorerExplainView:onEnter( )
	
end

function TheHeavensExplorerExplainView:onExit( )
	
end

function TheHeavensExplorerExplainView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensExplorerExplainView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensExplorerExplainView:onCloseButtonClick()
	self:call("closeSelf")
end

return TheHeavensExplorerExplainView