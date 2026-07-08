--@Description: 召回道具兑换商城，类型115
--@Author: HanXiaoQiang
--@Date: 2020-07-24 14:30:21
--@LastEditTime: 2020-07-24 14:30:30
--@LastEditors: HanXiaoQiang
local MSG_TOOL_CHANGE = "msg.tool.change"
--商店类型
local SHOPTYPE = {
    general = 1,
    senior = 2
}
local CallFriendsShopView = class('CallFriendsShopView', PopupBaseView)

function CallFriendsShopView:create()
    local view = CallFriendsShopView.new()
    Drequire("game.callFriends_v2.shop.CallFriendsShopView_ui"):create(view, 1)
    if view:initView() then return view end
end

function CallFriendsShopView:ctor()
    self.shopCtrl = Drequire("game.shop.ShopMallController").new(115)
end

function CallFriendsShopView:initView()
    self.ui.m_btnLabel1:setString(getLang("45005656"))
    self.ui.m_btnLabel2:setString(getLang("45005657"))
    self.ui.m_btn1:setEnabled(false)
    self.ui.m_btn2:setEnabled(true)
    self.m_shopIndex = SHOPTYPE.general
    self.itemA_Id = 36005471 --道具A Id
    self.itemB_Id = 36005472 --道具B Id
    self:updateNumber()
    self.shopCtrl:getSellItem()
    self.ui.m_titleTxt:setString(getLang("45005655"))
    return true
end

function CallFriendsShopView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView", "game.callFriends_v2.shop.CallFirendsShopCell", 1, 10, "FestivalStoreCell")
end

function CallFriendsShopView:updateNumber()
    local id = self.m_shopIndex == SHOPTYPE.general and self.itemA_Id or self.itemB_Id
    local comumeItemID = id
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

function CallFriendsShopView:refreshView()
    self:updateNumber()
    local totalData = self.shopCtrl:getShopItemInfo()
    self.itemData = {}
    for k,v in ipairs(totalData) do
        local info = v.m_info or {}
        local page = atoi(info.page)
        if page == self.m_shopIndex then
            table.insert(self.itemData,v)
        end
    end
    -- dump(self.itemData, "self.itemData")
    self.ui:setTableViewDataSource("m_listTableView", self.itemData)
end


function CallFriendsShopView:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        self.shopCtrl:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function CallFriendsShopView:onEnter()
    registerScriptObserver(self,self.updateNumber, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.refreshView, self.shopCtrl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.refreshView, self.shopCtrl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, "KnightActStore_BuyConfirm")
end

function CallFriendsShopView:onExit()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, self.shopCtrl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtrl.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, "KnightActStore_BuyConfirm")
end

function CallFriendsShopView:onClickBtn1()
    if self.m_shopIndex == SHOPTYPE.general then
        return 
    end
    self.m_shopIndex = SHOPTYPE.general
    self:refreshView()
    self.ui.m_btn1:setEnabled(false)
    self.ui.m_btn2:setEnabled(true)
end

function CallFriendsShopView:onClickBtn2()
	if self.m_shopIndex == SHOPTYPE.senior then
        return 
    end
    self.m_shopIndex = SHOPTYPE.senior
    self:refreshView()
    self.ui.m_btn1:setEnabled(true)
    self.ui.m_btn2:setEnabled(false)
end

return CallFriendsShopView

