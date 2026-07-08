local MSG_TOOL_CHANGE = "msg.tool.change"
local KnightActStoreView = class('KnightActStoreView', cc.Layer)

function KnightActStoreView:create(viewSize)
    local view = KnightActStoreView.new()
    Drequire("game.knightActivity.mall.KnightActStoreView_ui"):create(view, 0, viewSize)
    if view:initView() then return view end
end

function KnightActStoreView:ctor()
    self.shopCtrl = Drequire("game.shop.ShopMallController").new(114)
end

function KnightActStoreView:initView()
	self.itemId = 36005054 --道具ID
    self:updateNumber()
    self.shopCtrl:getSellItem()
    return true
end

function KnightActStoreView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView", "game.knightActivity.mall.KnightActStoreCell", 1, 10, "FestivalStoreCell")
end

function KnightActStoreView:updateNumber()
    local comumeItemID = tonumber(self.itemId)
    if comumeItemID > 0 then
        CCCommonUtilsForLua:createGoodsIcon(tostring(comumeItemID), self.ui.m_itemPicNode, cc.size(36, 36))
        self.ui.m_itemPicNode:removeChildByTag(GOODS_BG_TAG)

        local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
        if tinfo == nil then
            return
        end

        local count = tinfo:call("getCNT")
        self.ui.m_itemNumLabel:setString('X' .. count)
    end
end

function KnightActStoreView:updateUI()
    self.itemData = self.shopCtrl:getShopItemInfo()
    -- dump(self.itemData, "self.itemData")
    self.ui:setTableViewDataSource("m_listTableView", self.itemData)
end

function KnightActStoreView:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        self.shopCtrl:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function KnightActStoreView:onEnter()
    registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.updateUI, self.shopCtrl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.updateUI, self.shopCtrl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, "KnightActStore_BuyConfirm")
end

function KnightActStoreView:onExit()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, self.shopCtrl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtrl.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, "KnightActStore_BuyConfirm")
end

return KnightActStoreView