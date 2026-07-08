local ChangeServer2025CostRuleView = class("ChangeServer2025CostRuleView", PopupBaseView)

function ChangeServer2025CostRuleView:create()
	local view = ChangeServer2025CostRuleView.new()
	Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025CostRuleView_ui"):create(view, 0)
	if view:initView()  then return view end
end

function ChangeServer2025CostRuleView:initView()
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()

    self.ui.m_personalScore:setString(getLang("360750", self.ctrl.m_myPersonalRating))
    self.ui.m_averageScore:setString(getLang("360751", self.ctrl.m_avgPersonalRating))
   
    local strValue = getLang("360752")
    local ts = cc.size(460,410)
    local tcolor = cc.c3b(188,188,188)
    local fs = 18
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,fs})
    self.ui.m_lableNode:addChild(resLabel)

    registerTouchHandler(self)
    self:setTouchEnabled(true)

	return true
end

function ChangeServer2025CostRuleView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

function ChangeServer2025CostRuleView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x ,y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function ChangeServer2025CostRuleView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

return ChangeServer2025CostRuleView
