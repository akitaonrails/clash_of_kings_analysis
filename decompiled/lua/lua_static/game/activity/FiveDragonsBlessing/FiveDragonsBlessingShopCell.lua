-- @Author:fenghaibin 
-- @Date: 2022-12-15
-- @Description: 五龙送福活动 商店cell
local superCell = Drequire("game.shop.ShopMallCell")
local FiveDragonsBlessingShopCell = class("FiveDragonsBlessingShopCell", superCell)

function FiveDragonsBlessingShopCell:create()
    return FiveDragonsBlessingShopCell:new()
end

function FiveDragonsBlessingShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FiveDragonsBlessingShopCell.ccbi",0,nil,true,
    {"onBuyButtonClick"})
    self.messagePosted = 'on_five_dragon_shop_buy'
    self.ui.m_numNode:setPositionY(-30)
end

function FiveDragonsBlessingShopCell:showOther()
    local info = self.m_info.m_info
    local itemNumTxt = table.concat({'x',atoi(info.itemNum)})
    self.ui.m_itemNum:setString(itemNumTxt)
    self.ui.m_desLabel:setVisible(false)

    local shopData = self.m_info
    self.ui.m_itemNumLabel:setString(shopData:getItemSellPrice())
end

function FiveDragonsBlessingShopCell:onBuyButtonClick()
    local shopData = self.m_info
    local comumeItemID = tonumber(shopData:getCurrencyId())
    local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
    if tinfo == nil then
        return
    end
    local price = tonumber(shopData:getItemSellPrice())
    local count = tinfo:call("getCNT")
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
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or 'blankFrame.png'
    params.id = shopData:getShopTargetId()
    params.iconNum = atoi(shopData.m_info.itemNum)
    params.scrollDes = true

    local view = StoreBuyConfirmDialogForLua:create(params)
    view.ui.m_costNum:setAnchorPoint(0.5, 0.5)
    PopupViewController:addPopupView(view)
end

return FiveDragonsBlessingShopCell