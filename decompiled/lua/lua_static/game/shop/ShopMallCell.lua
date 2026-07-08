local ShopMallCell = class("ShopMallCell", cc.TableViewCell)

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

local default_ccb = "game.activity.FestivalStore.FestivalStoreCell_ui"

function ShopMallCell:create(ccb_ui, messagePosted)
    return ShopMallCell.new(ccb_ui, messagePosted)
end

function ShopMallCell:ctor(ccb_ui, messagePosted)
    Drequire(ccb_ui or default_ccb):create(self)
    -- registerTouchHandler(self)
    -- self:setTouchEnabled(true)
    -- self:setSwallowsTouches(false)

    self.messagePosted = messagePosted
    if not ccb_ui then
        local viewSize = self.ui.m_nodeDesc:getContentSize()
        self.desc_marquee = cc.Marquee:createFull("", {x=0, y=0, width=viewSize.width, height=viewSize.height}, 18, 10, cc.MARQUEE_STYLE_UP, cc.c3b(184,172,132), cc.VERTICAL_TEXT_ALIGNMENT_TOP, "Helvetica")
        self.desc_marquee:setVisible(false)
        self.ui.m_nodeDesc:addChild(self.desc_marquee)
    end
end

local TYPE2_EQUIPMENT = 2
function ShopMallCell:refreshCell(info , idx) 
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
        num = 1,
        txtBg = true
    }

    self.ui.m_iconNode:removeAllChildren()
    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.ui.m_iconNode,
                iconSize = 80,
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
    local conditionOk = self:checkBuyCondition()
    if canBuyNum > 0 and hasBuyNum >= canBuyNum then
        self.ui.m_buyButton:setEnabled(false)
    else
        self.ui.m_buyButton:setEnabled(conditionOk)
    end

    -- 显示购买数量信息
    if canBuyNum > 0 then
        self.ui.m_numNode:setVisible(true)
        self.ui.m_lLabel:setString(hasBuyNum)
        self.ui.m_rLabel:setString(canBuyNum)
        self.ui.m_lineLabel:setString('/')
    else
        self.ui.m_numNode:setVisible(false)
    end

    --[[tagType=1，tagValue=new
        tagType=2，tagValue=数值
        tagType=0，tagValue= 空，不显示任何tag]]

    if shopData.m_info.tagType == nil or shopData.m_info.tagType == "0" then 
        if self.ui.m_newSpriteBg ~= nil then 
            self.ui.m_newSpriteBg:setVisible(false)
            self.ui.m_newTagSprite:setVisible(false)
        end
        
        if shopData:checkBeHot() then
            self.ui.m_hotSprite:setVisible(true)
        else
            self.ui.m_hotSprite:setVisible(false)
        end
    else
        self.ui.m_hotSprite:setVisible(false)
        if self.ui.m_newSpriteBg ~= nil then 
            if shopData.m_info.tagType == "1" then --new 
                self.ui.m_newSpriteBg:setVisible(false)
                self.ui.m_newTagSprite:setVisible(true)
            elseif shopData.m_info.tagType == "2" then --数值
                self.ui.m_newSpriteBg:setVisible(true)
                self.ui.m_newTagSprite:setVisible(false)
                self.ui.m_hotPTxt:setString( shopData.m_info.tagValue.."%" )
            end
        end
    end
    

    -- 显示消耗道具图标
    local comumeItemID = shopData:getCurrencyId()
    if tonumber(comumeItemID) > 0 then
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        self.ui.m_itemNode1:removeAllChildren()
        self.ui.m_itemNode1:addChild(icon)

        self.ui.m_itemNumLabel:setString('X' .. shopData:getItemSellPrice())
    end
    --子类展示其他信息
    self:showOther()
end

--子类展示其他信息
function ShopMallCell:showOther()
    dump("override me if necessary")
end

--购买条件等级检查
function ShopMallCell:checkBuyCondition()
    dump("override me if necessary")
    return true
end

function ShopMallCell:onBuyButtonClick()
    -- local info = self.m_info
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
    params.moneyIcon = CCCommonUtilsForLua:call("getIcon", tostring(shopData:getCurrencyId()))
    params.id = shopData:getShopTargetId()

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
end

return ShopMallCell