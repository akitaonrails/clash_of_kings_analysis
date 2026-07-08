local message = "MonthCoinShopBuy_Message"
local AllStoreMonthCoinCell = class("AllStoreMonthCoinCell", cc.Layer)

function AllStoreMonthCoinCell:create(idx)
    local ret = AllStoreMonthCoinCell.new()
    require("game.shop.monthCoinShop.AllStoreMonthCoinCell_ui"):create(ret)
    return ret
end

function AllStoreMonthCoinCell:createEquipmentIcon(eqItemId, iconNode)
    local itemData = { type = 1, itemId = eqItemId, num = 1 }
    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = iconNode,
                iconSize = 80,
                numLabel = nil,
                beTouch = false,       
                touchParentNode = nil   
                })
end

function AllStoreMonthCoinCell:refreshCell(info , idx)
    -- dump(info, "AllStoreShaLuCell:refreshCell+++"..idx)
    self.m_buyLeft = 0
    self.m_nowValue = 0
    self.m_itemId = ""
    self.m_id = ""
    self.ui.node_unLockNode:setVisible(false)
    local buttonEnabled = true
    self.ui.m_buyButton:setEnabled(true)
    self.m_info = info
    
    --name UI
    if info.m_item_id then
        self.m_itemId = info.m_item_id
        self.ui.m_iconNode:removeAllChildren()
        if info.m_type2 == 2 then --装备
            self:createEquipmentIcon(self.m_itemId, self.ui.m_iconNode)
        else
            CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.m_itemId), self.ui.m_iconNode, CCSize(80, 80))
        end
        --name
        local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(info.m_item_id), "name"))
        self.ui.m_label1:setString(nameStr)
        --desc
        local descStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(info.m_item_id), "description"))
        -- self.ui.m_label2:setString(descStr)
        self.ui.m_nodeDesc:removeAllChildren()
        local descLabel = cc.Label:createWithSystemFont(descStr, "Helvetica", 18, cc.size(0.0,0))
        descLabel:setPosition(cc.p(0,0))
        descLabel:setAnchorPoint(cc.p(0, 0))
        descLabel:setSystemFontSize(18)
        descLabel:setColor(cc.c3b(184,172,132))
        descLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        descLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
        descLabel:setDimensions(self.ui.m_nodeDesc:getContentSize().width, 0)
        if descLabel:getContentSize().height > self.ui.m_nodeDesc:getContentSize().height then
            local scrollView = cc.ScrollView:create()
            if scrollView ~= nil then
                scrollView:setViewSize(self.ui.m_nodeDesc:getContentSize())
                scrollView:setPosition(cc.p(0,0))
                scrollView:setScale(1.0)
                scrollView:ignoreAnchorPointForPosition(true)
                scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
                self.ui.m_nodeDesc:addChild(scrollView);
                local mainNode = cc.Node:create();
                scrollView:addChild(mainNode);
                mainNode:addChild(descLabel)
                mainNode:setPosition(cc.p(0, 0))
                scrollView:setContentSize(descLabel:getContentSize())
                scrollView:setContentOffset(CCPoint(0, self.ui.m_nodeDesc:getContentSize().height - descLabel:getContentSize().height))
                scrollView:setTouchEnabled(true)
            end
        else
            descLabel:setAnchorPoint(cc.p(0.5, 0.5))
            descLabel:setPositionX(self.ui.m_nodeDesc:getContentSize().width / 2)
            descLabel:setPositionY(self.ui.m_nodeDesc:getContentSize().height / 2)
            self.ui.m_nodeDesc:addChild(descLabel)
        end 
    end
    --buy times limit
    self.ui.m_pNodeNum:setVisible(false)

    local maxNum = info.m_buy_times_refresh_count 
    local hasBuyNum = info.m_totalBuy
    if maxNum > 0 then
        self.m_buyLeft = maxNum - hasBuyNum
        self.ui.m_pNodeNum:setVisible(true)
        self.ui.m_numLabel1:setString(hasBuyNum .. "/" .. maxNum)
        self.ui.m_canBuyTip:setString(getLang(info.m_showLimit, maxNum))
        if self.m_buyLeft <= 0 then
            buttonEnabled = false
        end
    else
        if info.m_buy_times_daily and info.m_todayBuy and tonumber(info.m_buy_times_daily) > 0 then
            self.m_buyLeft = tonumber(info.m_buy_times_daily) - tonumber(info.m_todayBuy)
            self.ui.m_pNodeNum:setVisible(true)
            self.ui.m_numLabel1:setString(info.m_todayBuy .. "/" .. info.m_buy_times_daily)
            self.ui.m_canBuyTip:setString(getLang(info.m_showLimit, info.m_buy_times_daily))
            if self.m_buyLeft == 0 then
                buttonEnabled = false
            end
        end
    end

    --
    if self.m_buyLeft <= 0 then
        self.ui.m_buyNode:setVisible(false)
        self.ui.m_sellOutNode:setVisible(true)
        self.ui.m_refresTip:setString(getLang("102164"))
        self.ui.m_sellOutTip:setString(getLang("3200152"))
    else
        self.ui.m_buyNode:setVisible(true)
        self.ui.m_sellOutNode:setVisible(false)
    end

    --button
    local tinfo = ToolController:call("getToolInfoForLua", info.m_value_item)
    local myItemCount = tinfo and tinfo:call("getCNT") or 0
    self.ui.m_moneyLabel:setColor(cc.c3b(255, 255, 255))
    if info.m_value_item_num and info.m_value_item_num > 0 then
        self.m_nowValue = info.m_value_item_num
        self.ui.m_moneyLabel:setString(CC_CMDITOA(info.m_value_item_num))
        if myItemCount < info.m_value_item_num then 
            buttonEnabled = false
            self.ui.m_moneyLabel:setColor(cc.c3b(255, 0, 0))
        end
    end
    self.ui.m_buyButton:setEnabled(buttonEnabled)
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(info.m_value_item), "icon")..".png"
    self.moneyIcon = iconName
    local goldSpr = CCLoadSprite:call("createSprite", iconName, CCLoadSpriteType.CCLoadSpriteType_GOODS)
    if goldSpr then
        CCCommonUtilsForLua:setSpriteMaxSize(goldSpr, 40, true)
        self.ui.m_moneyNode:removeAllChildren()
        self.ui.m_moneyNode:addChild(goldSpr)
    end

    if self.m_nowValue > 0 then
        local moneyCanBuy = math.floor(myItemCount / self.m_nowValue)
        -- if not info.m_buy_times_daily or not info.m_todayBuy or tonumber(info.m_buy_times_daily) <= 0 then
        --     self.m_buyLeft = moneyCanBuy
        -- else
            self.m_buyLeft = math.max(math.min(self.m_buyLeft , moneyCanBuy) , 0)
        -- end
    end
    --hot discount
    self.ui.m_newHotNodeL:setVisible(false)
    if info.m_sale then
        if tonumber(info.m_sale) == 99 then
            self.ui.m_newHotNodeL:setVisible(true)
            self.ui.m_newHotSprRL:setVisible(true)
        elseif tonumber(info.m_sale) > 0 and tonumber(info.m_sale) < 10 then
            self.ui.m_newHotNodeL:setVisible(true)
            self.ui.m_newHotSprRL:setVisible(false)
            self.ui.m_newHotTxtL:setString(((10 - tonumber(info.m_sale)) * 10 ) .. "%")
        end
    end
    if info.m_id then
        self.m_id = info.m_id
    end
end

function AllStoreMonthCoinCell:onEnterFrame()
    if self.m_info.m_nextFlushTime then
        local now = GlobalData:call("getTimeStamp")
        local remain = self.m_info.m_nextFlushTime - now
        if remain > 0 then
            if self.m_buyLeft <= 0 then
                self.ui.m_refreshTimeTip:setVisible(true)                
                self.ui.m_refreshTimeTip:setString(format_time(remain))
            end
        else
            self.ui.m_refreshTimeTip:setVisible(false)
        end
    else
        self.ui.m_refreshTimeTip:setVisible(false)
    end
end

function AllStoreMonthCoinCell:onEnter()
    self:onEnterFrame()
    local function update() self:onEnterFrame() end
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 1.0, false)
end

function AllStoreMonthCoinCell:onExit()
    cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end

function AllStoreMonthCoinCell:onBuyButtonClick(  )
    if self.m_itemId and self.m_nowValue > 0 and self.m_buyLeft > 0 then
        local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
        local params = {}
        params.itemId = self.m_itemId
        params.maxNum = self.m_buyLeft
        params.messagePosted = message
        params.singlePoint = self.m_nowValue
        params.moneyIcon = self.moneyIcon
        params.id = self.m_id
        local view = StoreBuyConfirmDialogForLua:create(params)
        PopupViewController:addPopupView(view)
    end
end

return AllStoreMonthCoinCell