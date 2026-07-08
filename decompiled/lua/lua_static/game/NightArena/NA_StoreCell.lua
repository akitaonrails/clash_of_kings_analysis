local superClass = Drequire("game.shop.ShopMallCell")
local NA_StoreCell = class("NA_StoreCell", superClass)

function NA_StoreCell:create(_, info)
    return NA_StoreCell.new(nil, info.notifyKey)
end

function NA_StoreCell:refreshCell(info , idx) 
    -- dump(info,"KingReturnLoginActivityFestStoreCell:refreshCell+++",10)   
    self.m_info = info
    local shopData = info
    local createDataItemType = 0

    local itemId = shopData:getBuyItemId()
    createDataItemType = shopData:getItemType()
    -- 显示图标（带tip）
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = 1
    }

    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.ui.m_iconNode,
                iconSize = 70,
                numLabel = nil,
                -- beTouch = false,   --默认可以触摸
                -- -- touchParentNode = self.m_info.parent,
                beTouch = true,   --默认可以触摸
                touchParentNode = self:getParent(),
                })

    -- local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
    -- self.ui.m_nameLabel:setString(tostring(name))
    --装备
    self.ui.m_desLabel:setVisible(true)
    if createDataItemType == 1 then
        local id = tostring(itemId)
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", id, "name")
        self.ui.m_nameLabel:setString(getLang(name))
        local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", id, "description")
        self.ui.m_desLabel:setString(getLang(desc))
    else
        local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
        if toolInfo then
            local name = toolInfo:call("getName")
            self.ui.m_nameLabel:setString(name)
            local desc = toolInfo:getProperty("des")
            self.ui.m_desLabel:setString(getLang(desc))
        end
    end

    --对爆框处理
    if self.desc_marquee then
        if self.ui.m_desLabel:getContentSize().height > 60 then
            self.ui.m_desLabel:setVisible(false)
            self.desc_marquee:setVisible(true)
            self.desc_marquee:setString(self.ui.m_desLabel:getString())
        else
            self.ui.m_desLabel:setVisible(true)
            self.desc_marquee:setVisible(false)
        end
    end

    -- 显示购买按钮的状态
    local canBuyNum = shopData:getAllCanBuyNum()
    local hasBuyNum = shopData:getHasBuyNum()

    if self.labelProcess == nil then
        self.labelProcess = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
        self.labelProcess:setPosition(cc.p(0,45))
        self.labelProcess:setColor(cc.c3b(255,255,255))
        self.labelProcess:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        self.labelProcess:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
        self.ui.m_itemNode1:getParent():addChild(self.labelProcess)
    end
    if canBuyNum > 0 then
        self.labelProcess:setString(string.format("%d/%d", hasBuyNum, canBuyNum))
    else
        self.labelProcess:setString("")
    end
    local conditionOk = canBuyNum <= 0 or hasBuyNum < canBuyNum
    self.ui.m_buyButton:setEnabled(conditionOk)

    -- 显示购买数量信息
    self.ui.m_lineLabel:setString('x' .. info.m_info.minNum)

    self.ui.m_hotSprite:setVisible(shopData:checkBeHot())

    -- 显示消耗道具图标
    if string.isNilOrEmpty(info.currIcon) then
        local comumeItemID = shopData:getCurrencyId()
        if tonumber(comumeItemID) > 0 then
            local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
            local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
            self.ui.m_itemNode1:addChild(icon)
            
            self.ui.m_itemNumLabel:setString('x' .. shopData:getItemSellPrice())
        end
    else
        local icon = CCLoadSprite:createSprite(info.currIcon)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        self.ui.m_itemNode1:addChild(icon)
        self.ui.m_itemNumLabel:setString('x' .. shopData:getItemSellPrice())
    end
    --子类展示其他信息
    self:showOther()
end

function NA_StoreCell:onBuyButtonClick()
    local shopData = self.m_info
    local price = tonumber(shopData:getItemSellPrice())
    local maxBuyMoney = math.max(1, math.floor(shopData.currCnt / price))

    local params = {}
    params.itemId = shopData:getBuyItemId()
    local maxNum = shopData:getBuyCount()
    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
    params.messagePosted = self.messagePosted
    params.priceType = tonumber(shopData:getCurrencyId())
    params.singlePoint = price
    params.moneyIcon = shopData.currIcon
    params.hasNum = shopData.currCnt
    params.id = shopData:getShopTargetId()

    local view = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua"):create(params)
    PopupViewController:addPopupView(view)
end

return NA_StoreCell