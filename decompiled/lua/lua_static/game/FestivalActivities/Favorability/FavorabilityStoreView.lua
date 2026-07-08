local FavorabilityStoreView = class("FavorabilityStoreView", PopupBaseView)

function FavorabilityStoreView:create(actId)
    local view = FavorabilityStoreView.new(actId)
    Drequire("game.FestivalActivities.Favorability.FavorabilityDonateView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FavorabilityStoreView:ctor(actId)
    self.actId = actId
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
    self.shopCtrl = Drequire("game.shop.ShopMallController").new(102)
end

function FavorabilityStoreView:initView()
    self:updateScore()
    self.shopCtrl:getSellItem()
    self.ui.m_titleTxt:setString(getLang("650164"))
    return true
end

function FavorabilityStoreView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_listTableView", "game.FestivalActivities.Favorability.FavorabilityStoreCell", 1, 10, "FavorabilityStoreCell")
end

function FavorabilityStoreView:updateScore()
    local data = self.ctrl:getData(self.actId)
	if not data then return end
    
    self.ui.m_contentTxt:setString(getLang("650171", CC_CMDITOA(data.score)))
    self.ui.m_limitTxt:setString(getLang("650170", CC_CMDITOA(data.todayGetScore), CC_CMDITOA(data.todayGetScoreLimit)))
end

function FavorabilityStoreView:updateUI()
    self.itemData = self.shopCtrl:getShopItemInfo()
    for index, _ in ipairs(self.itemData) do
        self.itemData[index].actId = self.actId
    end
    dump(self.itemData, "self.itemData")
    self.ui:setTableViewDataSource("m_listTableView", self.itemData)
end

function FavorabilityStoreView:onConfirmBuy(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.shopId and tbl.count then
        self.shopCtrl:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function FavorabilityStoreView:onEnter()
    local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateScore()
		end
	end
	local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
    registerScriptObserver(self, self.updateUI, self.shopCtrl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.updateUI, self.shopCtrl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, "FavorabilityStore_BuyConfirm")
end

function FavorabilityStoreView:onExit()
    unregisterScriptObserver(self, self.shopCtrl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtrl.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, "FavorabilityStore_BuyConfirm")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

return FavorabilityStoreView