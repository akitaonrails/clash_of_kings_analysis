local VoidBattlefieldProfitView = class("VoidBattlefieldProfitView", PopupBaseView)

function VoidBattlefieldProfitView:create()
    local view = VoidBattlefieldProfitView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldProfitView_ui"):create(view, 0)
    view:initView()
    return view
end

function VoidBattlefieldProfitView:initView()
    if self.profitNode == nil then
        local viewSize = self.ui.m_listNode:getContentSize()
        self.profitNode = Drequire("game.VoidBattlefield.VoidBattlefieldProfitDetailNode"):create(viewSize)
        self.ui.m_listNode:addChild(self.profitNode)
    end
end

function VoidBattlefieldProfitView:onEnter()
    UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(_lang("4514065"))
end

function VoidBattlefieldProfitView:onExit()

end

function VoidBattlefieldProfitView:onPopupReturnClick()
    PopupViewController:call("removePopupView", self)
end

function VoidBattlefieldProfitView:onTipBtnClick()
    LuaController:call("showFAQ","45300")
    -- YesNoDialog:show(getLang("9401150")) 
end

return VoidBattlefieldProfitView