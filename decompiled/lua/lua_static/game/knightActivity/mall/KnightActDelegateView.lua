local KnightActDelegateView = class("KnightActDelegateView", PopupBaseView)

function KnightActDelegateView:ctor()
    Drequire("game.CommonPopup.CommonEmptyView_ui"):create(self, 1)
    self:initView()
end

function KnightActDelegateView:initView()
    self.ui.m_tipBtn:setVisible(false)

    local viewSize = self.ui.m_listNode:getContentSize()
    local storeLayer = Drequire("game.knightActivity.mall.KnightActStoreView"):create(viewSize)
    self.ui.m_listNode:addChild(storeLayer)
end

function KnightActDelegateView:onEnter()
    UIComponent:call("showPopupView", 0)
    self:setTitleName(getLang("682120"))
end

return KnightActDelegateView