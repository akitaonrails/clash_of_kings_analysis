-- @Author:fenghaibin 
-- @Date: 2022-02-14
-- @Description: 砸金币活动 商店cell
local superCell = Drequire("game.shop.ShopMallCell")
local Anniversary12Shop = Drequire("game.anniversary12.Anniversary12Shop")
local Anniversary12ShopCell = class("Anniversary12ShopCell", superCell)

local  redColor  = cc.c3b(255, 103, 103)

function Anniversary12ShopCell:create()
    return Anniversary12ShopCell:new()
end

function Anniversary12ShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"AbyssWarShopCell.ccbi",0,nil,true,
    {"onBuyButtonClick"})
    self.messagePosted = 'on_abyss_war_shop_buy'
    self.ui.m_numNode:setPositionY(-30)
end

function Anniversary12ShopCell:showOther()
    local info = self.m_info.m_info
    local itemNumTxt = table.concat({"x",atoi(info.itemNum)})
    self.ui.m_itemNum:setString(itemNumTxt)
    self.ui.m_desLabel:setVisible(false)
end


function Anniversary12ShopCell:refreshCell(info , idx,totalNum) 
    -- dump(info,"KingReturnLoginActivityFestStoreCell:refreshCell+++",10)   
    self.m_info = info
    local shopData = info
    local createDataItemType = 0

    local itemId = shopData:getBuyItemId()
    createDataItemType = shopData:getItemType()
    -- 显示图标（带tip）

     self.ui.m_itemOut:setString(getLang("52237599"))
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = info.minNum,
        txtBg = true
    }
    
    self.ui.m_newPTxt:setString("New")
    self.ui.m_hotPTxt1:setString("Hot")
    
    self.ui.m_iconNode:removeAllChildren()
    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.ui.m_iconNode,
                iconSize = 94,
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
        --self:setSpriteGray(self.ui.rootNode,true)

        self.ui.m_itemNode1:setVisible(false)
        self.ui.m_itemNumLabel:setVisible(false)
        self.ui.m_itemOut:setVisible(true)
        
    else
        self.ui.m_buyButton:setEnabled(conditionOk)
         self.ui.m_itemNode1:setVisible(true)
        self.ui.m_itemNumLabel:setVisible(true)
          self.ui.m_itemOut:setVisible(false)
         --self:setSpriteGray(self.ui.rootNode,false)
    end
     
    self.ui.m_numNode:setVisible(false)

    
     if canBuyNum > 0 then
        self.ui.m_limitNum:setString(getLang("102173",hasBuyNum,canBuyNum))
         self.ui.m_limitNum:setVisible(true)
        -- self.ui.m_numNode:setVisible(true)
        -- self.ui.m_lLabel:setString(hasBuyNum)
        -- self.ui.m_rLabel:setString(canBuyNum)
        -- self.ui.m_lineLabel:setString('/')
    else
        self.ui.m_limitNum:setVisible(false)
        --self.ui.m_numNode:setVisible(false)
    end

    

    -- 显示购买数量信息
    -- if canBuyNum > 0 then
    --     -- self.ui.m_numNode:setVisible(true)
    --     -- self.ui.m_lLabel:setString(hasBuyNum)
    --     -- self.ui.m_rLabel:setString(canBuyNum)
    --     -- self.ui.m_lineLabel:setString('/')
    -- else
    --     --self.ui.m_numNode:setVisible(false)
    -- end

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

        self.ui.m_itemNumLabel:setString('x' .. shopData:getItemSellPrice())
    end

    self:updateTextColor(shopData:getItemSellPrice(),totalNum)
    --子类展示其他信息
    self:showOther()
end

function Anniversary12ShopCell:checkBuyCondition()
    return Anniversary12Shop.isShopItemExchangeable(self.m_info)
end
function Anniversary12ShopCell:setSpriteGray(node,isGray)
    
    
end 
function Anniversary12ShopCell:updateTextColor(price,totalNum)

   if price <= tonumber(totalNum) then
       self.ui.m_itemNumLabel:setColor(cc.c3b(255, 255, 255))
   else
        self.ui.m_itemNumLabel:setColor(redColor)
   end
end 

function Anniversary12ShopCell:updateCell(totalNum)
    -- self:updateTextColor(self.m_info:getItemSellPrice(),totalNum)
end 
   
function Anniversary12ShopCell:onEnter()
   -- gNotifierCenter:listen("Anniversary12ShopCell_update", self.updateCell, self)
end 

function Anniversary12ShopCell:onExit()
    gNotifierCenter:ignore("Anniversary12ShopCell_update", self.updateCell, self)
end 
function Anniversary12ShopCell:onBuyButtonClick()
    -- local info = self.m_info
    local shopData = self.m_info
    local ctl = Drequire("game.anniversary12.Anniversary12Controller").getInstance()
    local comumeItemID = tonumber(ctl:getCurrencyId())
    local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
    if tinfo == nil then
        return
    end
    local price = tonumber(shopData:getItemSellPrice())
    local count = tinfo:call("getCNT")
    local maxBuyMoney = math.max(1, math.floor(count / price))

    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua_New")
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

return Anniversary12ShopCell