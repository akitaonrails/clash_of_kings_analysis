
-- 新海域竞标规则界面
local SeaWarBiddingRuleView = class("SeaWarBiddingRuleView",
	function()
		return PopupBaseView:create()
	end
)

function SeaWarBiddingRuleView:create(params)
	local view = SeaWarBiddingRuleView.new()
	Drequire("game.seaWar.donate.SeaWarBiddingRuleView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function SeaWarBiddingRuleView:initView(params)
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

	self.params = params
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	self:addRuleContent()
	
	return true
end

function SeaWarBiddingRuleView:addRuleContent()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerRule:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerRule:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang("623551"), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function SeaWarBiddingRuleView:onEnter( )
	
end

function SeaWarBiddingRuleView:onExit( )
	
end

function SeaWarBiddingRuleView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SeaWarBiddingRuleView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SeaWarBiddingRuleView:onCloseButtonClick()
	self:call("closeSelf")
end

function SeaWarBiddingRuleView:onClickBtnInfo()
	local view = Drequire("game.seaWar.donate.SeaWarBiddingRankView"):create()
    PopupViewController:addPopupInView(view)
end

function SeaWarBiddingRuleView:onClickBtnConfirm()
	if not self.swCtrl.canChangeGroup then
		local tips = self.swCtrl.curSub2 ~= "match" and "80000149" or "80000147"
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(tips))
		return
	end
	if GlobalData:call("getPlayerInfo"):getProperty("officer") ~= "216000" then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000148"))
		return
	end
	local tempData = self.params.tempData
	local sid = atoi(tempData.sid)
	local groupStr = tempData.groupStr
	local pos = atoi(tempData.pos)
	local lpos = atoi(tempData.lpos)
	local power = atoi(tempData.score)

	local curIndex = self.swCtrl:getGroupIndex(self.swCtrl.curGroup)
	local cellIndex = self.swCtrl:getGroupIndex(groupStr)
	if curIndex <= cellIndex then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("164373"))
	else
		if self.swCtrl.ownCountryPower <= power then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000146"))
		else
			local function confirm()
				self.swCtrl:reqMathcGroupInfo(groupStr, pos, sid, lpos)
			end
			local cost = self.swCtrl:getChangeGroupCost()
			local costTbl = string.split(cost, "|")
			YesNoDialog:show(getLang(costTbl[1], costTbl[2], costTbl[3]), confirm)
		end
	end
end

return SeaWarBiddingRuleView