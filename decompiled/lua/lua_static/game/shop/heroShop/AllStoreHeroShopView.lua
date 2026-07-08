-- @Author:fenghaibin 
-- @Date: 2020-08-05
-- @Description:英雄商店view

local AllStoreHeroShopView = class("AllStoreHeroShopView", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function AllStoreHeroShopView:create(viewSize)
    local view = AllStoreHeroShopView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"AllStoreHeroShopView.ccbi",0,viewSize,true,nil)
    if view:initView(showData, rwdData) then
        return view
    end
end

function AllStoreHeroShopView:initView()
    self.shopCtl = Drequire("game.shop.ShopMallController").new(116)
	self:initTableView()
    self:updateView()
	return true
end

function AllStoreHeroShopView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_hero_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem()
end

function AllStoreHeroShopView:onExit()
    unregisterScriptObserver(self, "on_hero_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function AllStoreHeroShopView:refreshView(data)
	if not table.isNilOrEmpty( data ) then
		local innerContainer = self.ui.m_tableNode:getChildren()[1]
		local prevePosY = innerContainer:getPositionY()
        self:setTableViewDataSource("m_tableNode", data)
		if not self.m_hadInit then
			self.m_hadInit = true
		else
			innerContainer:setPositionY( prevePosY )
			self.ui.m_tableNode:scrollViewDidScroll(self.ui.m_tableNode)
		end
	end
end

function AllStoreHeroShopView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_tableNode", 
        "game.shop.heroShop.AllStoreHeroShopCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        8, "AllStoreHeroShopCell")
end

function AllStoreHeroShopView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function AllStoreHeroShopView:getDataBack( )
    local shopTbl = self.shopCtl:getShopItemInfo()
    self:refreshView(shopTbl)
end

function AllStoreHeroShopView:updateView()
    local currency = "36005586"
    local costGoodsStr = string.split(currency, ";")
    local num = 0
    for index, v in ipairs(costGoodsStr) do
        local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", v, "icon")..".png"
        local goldSpr = CCLoadSprite:call("createSprite", iconName, CCLoadSpriteType.CCLoadSpriteType_GOODS)
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(v))
        if goldSpr then
            CCCommonUtilsForLua:setSpriteMaxSize(goldSpr, 40, true)
            if index == 0 then
                self.ui.m_bPicNode:addChild(goldSpr)
                self.ui.m_bNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            elseif index == 1 then
                self.ui.m_rPicNode:addChild(goldSpr)
                self.ui.m_rNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            elseif index == 2 then
                self.ui.m_sPicNode:addChild(goldSpr)
                self.ui.m_sNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            end
        end
    end
end

function AllStoreHeroShopView:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
		self.shopCtl:buyShopItem(shopId, count)
	end
end

return AllStoreHeroShopView