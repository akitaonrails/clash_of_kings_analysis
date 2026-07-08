local QueenWorldCupView =
	class(
	"QueenWorldCupView",
	function()
		return PopupBaseView:create()
	end
)
QueenWorldCupView.__index = QueenWorldCupView

function QueenWorldCupView:create()
	local view = QueenWorldCupView.new()
	Drequire("game.QueenWorldCup.QueenWorldCupView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function QueenWorldCupView:initView()
	-- 打点
	
	CCLoadSprite:call("loadDynamicResourceByName", "QueenWorldCup_face")
	self.m_tab = 0
	self:addRuleContent()
	self:onBtnJoin()
	return true
end

function QueenWorldCupView:addRuleContent()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerRuleContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerRuleContent:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang("623450"), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function QueenWorldCupView:onBtnJoin()
	self:setViewByTab(1)
end

function QueenWorldCupView:onBtnOrganize()
	-- 功能未开启
	if CCCommonUtilsForLua:isFunOpenByKey("WorldCup_two") and self:isTab2ActivityClose() == false then
		self:setViewByTab(2)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
	end
end

-- 女神助力需要在结束时间前一天关闭
function QueenWorldCupView:isTab2ActivityClose()
	local isClose = false	
	local data = require("game.QueenWorldCup.QueenWorldCupController").getInstance().m_clientData.tab1 or {}
	-- local date_arr = string.split(data.new_date, "|")
	-- local config_arr = string.split(date_arr[#date_arr], ";")
	-- local end_stamp = self:getTimeStamp(config_arr[4])
	local now = os.time(os.date("!*t", os.time()))
	local end_stamp = self:getTimeStamp(data.end_date)
	if now > end_stamp - 86400 then
		isClose = true
	end
	return isClose
end

function QueenWorldCupView:getTimeStamp(timeStr)
	local time = 0
	if timeStr then
		-- 2019-10-17-00-00-00
		local arrTime = string.split(timeStr, "-")
		time = os.time({year=tonumber(arrTime[1] or ""),
							month=tonumber(arrTime[2] or ""),
							day=tonumber(arrTime[3] or ""),
							hour=tonumber(arrTime[4] or ""),
							min=tonumber(arrTime[5] or ""),
							sec=tonumber(arrTime[6] or "")})
	end
	return time 
end

function QueenWorldCupView:onBtnRule()
	self:setViewByTab(3)
end

function QueenWorldCupView:setViewByTab(tab)
	if self.m_tab == tab then
		return
	end

	self.m_tab = tab
	self.ui.m_btnJoin:setEnabled(self.m_tab ~= 1)
	self.ui.m_btnOrganize:setEnabled(self.m_tab ~= 2)
	self.ui.m_btnRule:setEnabled(self.m_tab ~= 3)
	self.ui.m_nodeJoin:setVisible(self.m_tab == 1)
	self.ui.m_nodeOrganize:setVisible(self.m_tab == 2)
	self.ui.m_nodeRule:setVisible(self.m_tab == 3)

	local config = {{node = self.ui.m_nodeJoin, view = "game.QueenWorldCup.QueenWorldCupJoinView"},
					{node = self.ui.m_nodeOrganize, view = "game.QueenWorldCup.QueenWorldCupTaskListView"}}
	if self.m_tab <= #config and self.m_tab > 0 then
		config[self.m_tab].node:removeAllChildren()
		local view = Drequire(config[self.m_tab].view):create()
		config[self.m_tab].node:addChild(view)
	end
end

function QueenWorldCupView:onEnter()
	UIComponent:call("showPopupView", 5)
end

function QueenWorldCupView:onExit()
	
end

function QueenWorldCupView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function QueenWorldCupView:onTipBtnClick()
	LuaController:call("showFAQ", "45308")
end

return QueenWorldCupView
