-- @Author:fenghaibin 
-- @Date: 2022-02-14
-- @Description: 砸金币活动 商店cell
local superCell = Drequire("game.shop.ShopMallCell")
local SmashGoldCoinsShopCell = class("SmashGoldCoinsShopCell", superCell)

function SmashGoldCoinsShopCell:create()
    return SmashGoldCoinsShopCell:new()
end

function SmashGoldCoinsShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SmashGoldCoinsShopCell.ccbi",0,nil,true,
    {"onBuyButtonClick"})
    self.messagePosted = 'on_smash_goldcoins_shop_buy'
    self.ui.m_numNode:setPositionY(-30)
end

function SmashGoldCoinsShopCell:showOther()
    local info = self.m_info.m_info
    local itemNumTxt = table.concat({'x',atoi(info.itemNum)})
    self.ui.m_itemNum:setString(itemNumTxt)
    self.ui.m_desLabel:setVisible(false)
end

return SmashGoldCoinsShopCell