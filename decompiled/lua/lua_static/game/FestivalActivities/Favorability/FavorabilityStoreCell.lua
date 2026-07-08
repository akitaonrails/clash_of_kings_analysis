local FavorabilityStoreCell = class("FavorabilityStoreCell", Drequire("game.shop.ShopMallCell"))

local currencyIcon = "favorability.png"

function FavorabilityStoreCell:create()
    return FavorabilityStoreCell.new("game.FestivalActivities.Favorability.FavorabilityStoreCell_ui", "FavorabilityStore_BuyConfirm")
end

function FavorabilityStoreCell:showOther()
    self.actId = self.m_info.actId
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()

    local actData = self.ctrl:getData(self.actId)
    local level = actData and actData.level or 0
    local levelLimit = self.m_info:getItemSellLevel()
    self.ui.node_unLockNode:setVisible(levelLimit > level)

    local name = self.ctrl:getFavorabilityName(levelLimit)
    self.ui.m_unlockTxt:setString(getLang("5530252", name))

    self.ui.m_itemNode1:removeAllChildren()
    local icon = CCLoadSprite:createSprite(currencyIcon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 44, true)
    self.ui.m_itemNode1:addChild(icon)

    self.ui.m_itemNumLabel:setString(CC_CMDITOA(self.m_info:getItemSellPrice()))
end

function FavorabilityStoreCell:checkBuyCondition()
    self.actId = self.m_info.actId
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
    local actData = self.ctrl:getData(self.actId)
    local level = actData and actData.level or 0
    local levelLimit = self.m_info:getItemSellLevel()
    return level >= levelLimit
end

function FavorabilityStoreCell:onBuyButtonClick()
    local shopData = self.m_info

    local actData = self.ctrl:getData(self.actId)
    local price = tonumber(shopData:getItemSellPrice())
    local count = actData and atoi(actData.score) or 0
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
    params.priceType = comumeItemID
    params.singlePoint = price
    params.moneyIcon = currencyIcon
    params.id = shopData:getShopTargetId()

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
end

return FavorabilityStoreCell