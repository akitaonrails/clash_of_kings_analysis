-- @Author:fenghaibin 
-- @Date: 2022-07-11
-- @Description: 新龙背包商店cell
local superCell = Drequire("game.shop.ShopMallCell")
local DragonBagShopCell = class("DragonBagShopCell", superCell)

function DragonBagShopCell:create()
    return DragonBagShopCell:new()
end

function DragonBagShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FestivalStoreCell.ccbi",0,nil,true,
    {'onBuyButtonClick','onBtnRedShow'})
    self.messagePosted = 'on_dragon_bag_shop_buy'

    self.shopMgr = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance()
    self.redCommond = self.shopMgr:getRedCommod()
    self.redQuery = self.shopMgr:getRedQuery()
    self.ui.m_redDotDes:setString(getLang('52512710'))
    self.ui.m_redDotSelectNode:setVisible(self.redQuery:checkOpen())
end

function DragonBagShopCell:showOther()
    self.ui.m_desLabel:setVisible(false)
    local shopData = self.m_info
    local comumeItemID = tonumber(shopData:getCurrencyId())
    if comumeItemID == 1 then
        local iconName = CCCommonUtilsForLua:call("getResourceIconByType", WorldResourceType.Gold)
        local pic = CCLoadSprite:call("createSprite", iconName)
        if pic then
            CCCommonUtilsForLua:setSpriteMaxSize(pic, 36, true)
            self.ui.m_itemNode1:removeAllChildren()
            self.ui.m_itemNode1:addChild(pic)
        end
    end
    self:refreshRedDot()
end

function DragonBagShopCell:onBuyButtonClick()
    local shopData = self.m_info
    local comumeItemID = tonumber(shopData:getCurrencyId())
    if comumeItemID == 1 then
        local price = tonumber(shopData:getItemSellPrice())
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local count = playerInfo:getProperty("gold")
        local maxBuyMoney = math.max(1, math.floor(count / price))

        local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
        local params = {}
        params.itemId = shopData:getBuyItemId()
        local maxNum = shopData:getBuyCount()
        if maxNum == -1 then
            params.maxNum = maxBuyMoney
        else
            params.maxNum = math.min(maxNum, maxBuyMoney)
        end
        params.messagePosted = self.messagePosted
        params.priceType = WorldResourceType.Gold
        params.singlePoint = price
        params.moneyIcon = CCCommonUtilsForLua:call("getResourceIconByType", WorldResourceType.Gold)
        params.id = shopData:getShopTargetId()

        local view = StoreBuyConfirmDialogForLua:create(params)
        PopupViewController:addPopupView(view)
    else
        superCell.onBuyButtonClick(self)
    end
end

function DragonBagShopCell:refreshRedDot()
    local shopData = self.m_info
    local showRedDot = self.redQuery:checkHaveRedDots(shopData.m_info.page, shopData:getShopTargetId())
    if showRedDot then
        self.ui.m_redDotRoot:addChild(utils.getExtendClass("redDot"):create())
    else
        self.ui.m_redDotRoot:removeAllChildren()
    end
    self.ui.m_selectedIcon:setVisible(self.redQuery:getRedModelLocalShow(shopData:getShopTargetId()))
end

function DragonBagShopCell:onBtnRedShow()
    local shopData = self.m_info
    self.redCommond:setRedModelLocalShow(shopData:getShopTargetId())
end

return DragonBagShopCell