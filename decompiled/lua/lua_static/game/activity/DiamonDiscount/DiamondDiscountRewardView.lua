
local DiamondDiscountRewardView = class("DiamondDiscountRewardView", 
	function()
    return PopupBaseView:create()
	end
	)
DiamondDiscountRewardView.__index =  DiamondDiscountRewardView

function DiamondDiscountRewardView:create(sourceData, title, tip)
 local view = DiamondDiscountRewardView.new()
    Drequire("game.activity.DiamonDiscount.DiamondDiscountRewardView_ui"):create(view)
    if view:initView(sourceData, title, tip) then
        return view
    end
    return false
end

function DiamondDiscountRewardView:initView(sourceData, title, tip)
    self:registerTouchFuncs()
    self.ui.m_titleLabel:setString(getLang(title))
    self.ui.m_labletips:setString(getLang(tip))
    self.ui:setTableViewDataSource("m_listTableView", sourceData)
    return true
end

function DiamondDiscountRewardView:onEnter()
    
end

function DiamondDiscountRewardView:onExit()
    
end

function DiamondDiscountRewardView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function DiamondDiscountRewardView:onTouchMoved(x, y)
    self.touchedInView = false
end

function DiamondDiscountRewardView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

function DiamondDiscountRewardView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end



return DiamondDiscountRewardView



