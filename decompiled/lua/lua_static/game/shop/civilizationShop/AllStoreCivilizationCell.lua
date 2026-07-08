local message = "Civilization_ShopBuy_Message"
local AllStoreCivilizationCell = class("AllStoreCivilizationCell", function()
    return cc.Layer:create()
end)

AllStoreCivilizationCell.__index = AllStoreCivilizationCell
function AllStoreCivilizationCell:create(idx)
    -- dump("AllStoreCivilizationCell:create+++")
    local ret = AllStoreCivilizationCell.new()
    require("game.shop.civilizationShop.AllStoreCivilizationCell_ui"):create(ret)
    return ret
end

function AllStoreCivilizationCell:createEquipmentIcon(eqItemId, iconNode)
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

function AllStoreCivilizationCell:refreshCell(info , idx)
    -- dump(info, "AllStoreCivilizationCell:refreshCell+++")
    self.m_buyLeft = 0
    self.m_nowValue = 0
    self.m_itemId = ""
    self.m_id = ""
    self.ui.node_unLockNode:setVisible(false)
    local buttonEnabled = false
    self.ui.m_buyButton:setEnabled(buttonEnabled)
    --unlock level
    local curPrestige = CivilizationController:getCivilizationPrestige()
    if info.m_prestige_level then
        local nowLevel = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        local needPrestigeLevel = tonumber(info.m_prestige_level)
        if nowLevel >= needPrestigeLevel then -- 可购买
            buttonEnabled = true
        else -- 不可购买
            self.ui.node_unLockNode:setVisible(true)
            local data = CivilizationController:getReputationLevelDatabyLevel(needPrestigeLevel)
            if data then
                if data.value then
                    self.ui.m_labelTopRight:setString(getLang("5530252",getLang(data.dialog) .. getLang(data.value)))
                else
                    self.ui.m_labelTopRight:setString(getLang("5530252",getLang(data.dialog)))
                end
            end
        end
    else 
        buttonEnabled = true
    end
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
    -- self.ui.m_confineLabel:setVisible(false)
    if info.m_buy_times_daily and info.m_todayBuy and tonumber(info.m_buy_times_daily) > 0 then
        self.m_buyLeft = tonumber(info.m_buy_times_daily) - tonumber(info.m_todayBuy)
        -- self.ui.m_confineLabel:setVisible(true)
        self.ui.m_pNodeNum:setVisible(true)
        self.ui.m_numLabel1:setString(info.m_todayBuy .. "/" .. info.m_buy_times_daily)
        -- self.ui.m_confineLabel:setString(getLang("5530251" , info.m_todayBuy .. "/" .. info.m_buy_times_daily))
        if self.m_buyLeft == 0 then
            buttonEnabled = false
        end
    end
    --button
    self.ui.m_moneyLabel:setColor(cc.c3b(255, 255, 255))
    if info.m_value1 and tonumber(info.m_value1) > 0 then
        self.m_nowValue = info.m_value1
        self.ui.m_moneyLabel:setString(CC_CMDITOA(info.m_value1))
        if CivilizationController:getCivilizationScore() < tonumber(info.m_value1) then -- 可购买
            buttonEnabled = false
            self.ui.m_moneyLabel:setColor(cc.c3b(255, 0, 0))
        end
    end
    self.ui.m_buyButton:setEnabled(buttonEnabled)
    local goldSpr = CCLoadSprite:call("createSprite", "civilizationScoreIcon.png")
    if goldSpr then
        CCCommonUtilsForLua:setSpriteMaxSize(goldSpr, 40, true)
        self.ui.m_moneyNode:addChild(goldSpr)
    end
    if self.m_nowValue > 0 then
        local moneyCanBuy = math.floor(CivilizationController:getCivilizationScore() / self.m_nowValue)
        if not info.m_buy_times_daily or not info.m_todayBuy or tonumber(info.m_buy_times_daily) <= 0 then
            self.m_buyLeft = moneyCanBuy
        else
            self.m_buyLeft = math.max(math.min(self.m_buyLeft , moneyCanBuy) , 0)
        end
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

function AllStoreCivilizationCell:onBuyButtonClick(  )
    if self.m_itemId and self.m_nowValue > 0 and self.m_buyLeft > 0 then
        local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
        local params = {}
        params.itemId = self.m_itemId
        params.maxNum = self.m_buyLeft
        params.messagePosted = message
        params.singlePoint = self.m_nowValue
        params.moneyIcon = "civilizationScoreIcon.png"
        params.id = self.m_id

        local view = StoreBuyConfirmDialogForLua:create(params)
        PopupViewController:addPopupView(view)
    end
end

return AllStoreCivilizationCell



