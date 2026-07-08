-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 商店 node

local SpringGiftFestivalShopNode = class("SpringGiftFestivalShopNode", cc.TableViewCell)

function SpringGiftFestivalShopNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalShopNode.ccbi",0,nil,true,
    {'onBtnBuy'})
end

function SpringGiftFestivalShopNode:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end


function SpringGiftFestivalShopNode:refreshNode( info, idx )
    if table.isNilOrEmpty(info) then
        return
    end
    self.m_info = info
    local buttonEnabled = true
    local shopData = info
    local createDataItemType = shopData:getItemType() or 0
    local itemId = shopData:getBuyItemId()
    local startNum = shopData:getItemSellPrice()
    local currId = shopData:getCurrencyId()
    local targetId = shopData:getShopTargetId()
    local itemNum = atoi(shopData.m_info.itemNum)
    local canBuyNum = shopData:getAllCanBuyNum()
    local hasBuyNum = shopData:getHasBuyNum()
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = itemNum
    }
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 75, nil, self.ui.m_numLabel1, nil, true)
    self.m_itemId = itemId
    self.m_id = targetId
    self.m_itemNum = itemNum
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", currId, "icon")..".png"
    -- local iconName = 'icon_SpringGiftFestival.png'
    self.moneyIcon = iconName
    -- local frame = CCLoadSprite:call("loadResource", iconName)
    -- if frame then
    --     self.ui.m_juanSpr:setSpriteFrame(frame)
    -- end

    local tinfo = ToolController:call("getToolInfoForLua", atoi(currId))
    local myItemCount = tinfo and tinfo:call("getCNT") or 0
    self.m_itemCount = myItemCount
    local leftCanBuyNum = canBuyNum - hasBuyNum
    if startNum and startNum > 0 then
        self.m_nowValue = startNum
        local tmpCanbuy = math.floor(myItemCount / startNum)
        self.m_canBuyNum = math.min(tmpCanbuy, math.max(0, leftCanBuyNum))
        self.ui.m_price:setString( '*' .. startNum )
        local csize = self.ui.m_price:getContentSize()
        self.ui.m_juanSpr:setPositionX(-csize.width / 2 - 5)
    end
    local name = utils.getItemNameByItemId(info.m_info.itemId)
    self.ui.m_itemName:setString(name)
    local limitStr = table.concat({info.m_info.alreadyBuyTimes, '/', info.m_info.buyTimes})
    self.ui.m_limitNum:setString(limitStr)
    local limitBuy = canBuyNum <= hasBuyNum
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_buyBg, limitBuy)
    -- CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_juanSpr, limitBuy)
    self.ui.m_btnBuy:setEnabled(not limitBuy)
end

function SpringGiftFestivalShopNode:onBtnBuy(  )
    if self.m_itemId and self.m_nowValue > 0 then   --and self.m_canBuyNum > 0 then
        local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
        local params = {}
        params.itemId = self.m_itemId
        params.maxNum = self.m_canBuyNum > 0 and self.m_canBuyNum or 1
        params.hasNum = self.m_itemCount
        params.messagePosted = "on_spring_gift_festival_shop_buy"
        params.singlePoint = self.m_nowValue
        params.moneyIcon = self.moneyIcon
        params.id = self.m_id
        params.iconNum = self.m_itemNum
        local view = StoreBuyConfirmDialogForLua:create(params)
        PopupViewController:addPopupView(view)
        view.ui.m_useBtn:setEnabled(self.m_canBuyNum > 0)
    end
end

return SpringGiftFestivalShopNode