local PubgStoreView = class("PubgStoreView", PopupBaseView)

function PubgStoreView:ctor()
    Drequire("game.CommonPopup.CommonEmptyView_ui"):create(self, 1)
    self:initView()
end

function PubgStoreView:initView()
    self.ui.m_tipBtn:setVisible(false)

    local viewSize = self.ui.m_listNode:getContentSize()
    local params = self:getStoreParams()
    local storeLayer = Drequire("game.Battlefield.room.PubgStoreLayer").new(viewSize, params)
    self.ui.m_listNode:addChild(storeLayer)
end

function PubgStoreView:getStoreParams()
    return 
        {
            mallId = 123,
            itemId = 36007538,
            descrip = "52098407",
            notifyKey = "PubgStore_BuyConfirm",
        }
end

function PubgStoreView:onEnter()
    UIComponent:call("showPopupView", 0)
    self:setTitleName(getLang("52098391"))
end

return PubgStoreView