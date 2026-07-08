--[[ 
    决战暗影岛商店
    @author: Awen
 ]]
local NA_StoreView = class("NA_StoreView", PopupBaseView)
local NA_Controller = require("game.NightArena.NA_Controller").getInstance()

function NA_StoreView:ctor()
    Drequire("game.CommonPopup.CommonEmptyView_ui"):create(self, 1)
    self:initView()
end

function NA_StoreView:initView()
    self.ui.m_tipBtn:setVisible(false)

    local viewSize = self.ui.m_listNode:getContentSize()
    local storeLayer = Drequire("game.NightArena.NA_StoreLayer").new(viewSize)
    self.ui.m_listNode:addChild(storeLayer)
end

function NA_StoreView:onEnter()
    self.ui.m_titleTxt:setString(getLang("52045453"))--52045453=暗影商店
end

return NA_StoreView