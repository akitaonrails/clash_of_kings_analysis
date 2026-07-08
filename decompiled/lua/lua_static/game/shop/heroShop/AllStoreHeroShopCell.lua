-- @Author:fenghaibin 
-- @Date: 2020-08-05
-- @Description:英雄商店cell

local AllStoreHeroShopCell = class("AllStoreHeroShopCell", cc.TableViewCell)
function AllStoreHeroShopCell:create()
    local cell = AllStoreHeroShopCell.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(cell,"AllStoreHeroShopCell.ccbi",0,viewSize,true,
        {"onBuyButtonClick"})
    return cell
end

function AllStoreHeroShopCell:refreshCell( info, idx )
    self.ui.m_sellOutNode:setVisible(false)
    self.ui.node_unLockNode:setVisible(false)
    self.ui.m_canBuyTip:setVisible(false)
    if table.isNilOrEmpty(info) then
        return
    end
    self.m_info = info
    local buttonEnabled = true
    local shopData = info
    local createDataItemType = shopData:getItemType() or 0
    local itemId = shopData:getBuyItemId()
    local price = shopData:getItemSellPrice()
    local currId = shopData:getCurrencyId()
    local isHot = shopData:checkBeHot()
    local targetId = shopData:getShopTargetId()
    local itemNum = atoi(shopData.m_info.itemNum)
    local startNum = price
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = itemNum
    }
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 90, nil, self.ui.m_numLabel1, nil, true)

    self.m_itemId = itemId
    self.m_id = targetId
    self.m_itemNum = itemNum
    --button
    local tinfo = ToolController:call("getToolInfoForLua", atoi(currId))
    local myItemCount = tinfo and tinfo:call("getCNT") or 0
    self.ui.m_moneyLabel:setColor(cc.c3b(255, 255, 255))
    if startNum and startNum > 0 then
        self.m_nowValue = startNum
        self.m_canBuyNum = math.floor(myItemCount / startNum) 
        self.ui.m_moneyLabel:setString(CC_CMDITOA(startNum))
        if myItemCount < startNum then 
            buttonEnabled = false
            self.ui.m_moneyLabel:setColor(cc.c3b(255, 0, 0))
        end
    end
    self.ui.m_buyButton:setEnabled(buttonEnabled)
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", currId, "icon")..".png"
    self.moneyIcon = iconName
    local goldSpr = CCLoadSprite:call("createSprite", iconName, CCLoadSpriteType.CCLoadSpriteType_GOODS)
    if goldSpr then
        CCCommonUtilsForLua:setSpriteMaxSize(goldSpr, 40, true)
        self.ui.m_moneyNode:removeAllChildren()
        self.ui.m_moneyNode:addChild(goldSpr)
    end

    --hot
    self.ui.m_newHotNodeL:setVisible(isHot)

    --name
    local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "name"))
    self.ui.m_label1:setString(nameStr)
    --desc
    local descStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "description"))

    local pa = self.ui.m_nodeDesc
    pa:removeAllChildren()
    local paSize = pa:getContentSize()
    local t_lb = utils.getExtendClass("adaptLabelTTF").create(descStr,
        paSize,{cc.c3b(184,172,132),18})
    local tx,ty = t_lb:getPosition()
    pa:addChild(t_lb)
    t_lb:setPosition(cc.p(tx + paSize.width /2,paSize.height))
end

function AllStoreHeroShopCell:onBuyButtonClick(  )
    if self.m_itemId and self.m_nowValue > 0 and self.m_canBuyNum > 0 then
        local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
        local params = {}
        params.itemId = self.m_itemId
        params.maxNum = self.m_canBuyNum
        params.messagePosted = "on_hero_shop_buy"
        params.singlePoint = self.m_nowValue
        params.moneyIcon = self.moneyIcon
        params.id = self.m_id
        params.iconNum = self.m_itemNum
        local view = StoreBuyConfirmDialogForLua:create(params)
        PopupViewController:addPopupView(view)
    end
end

return AllStoreHeroShopCell