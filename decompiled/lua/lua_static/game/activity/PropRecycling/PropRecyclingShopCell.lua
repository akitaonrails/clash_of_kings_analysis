-- @Author:fenghaibin 
-- @Date: 2022-07-05
-- @Description: 不稳定智慧商店cell
local superCell = Drequire("game.shop.ShopMallCell")
local PropRecyclingShopCell = class("PropRecyclingShopCell", superCell)


local PropRecycCtl = require("game.activity.PropRecycling.PropRecyclingController").getInstance()

function PropRecyclingShopCell:create()
    return PropRecyclingShopCell:new()
end


function PropRecyclingShopCell:refreshCell(info , idx,toScore) 
    -- dump(info,"KingReturnLoginActivityFestStoreCell:refreshCell+++",10)   
    self.m_info = info
    self.toScore = toScore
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
    local canBuyNum = shopData:getAllCanBuyNum() or 0
    local hasBuyNum = shopData:getHasBuyNum() or 0
    local conditionOk = self:checkBuyCondition()
    if canBuyNum > 0 and hasBuyNum >= canBuyNum then
        self.ui.m_buyButton:setEnabled(false)
    else
        self.ui.m_buyButton:setEnabled(conditionOk)
    end
    self.ui.m_numNode:setVisible(false)
    -- 显示购买数量信息
    if canBuyNum > 0 then
      --  self.ui.m_numNode:setVisible(true)
        --  self.ui.m_lLabel:setString(hasBuyNum)
        -- self.ui.m_rLabel:setString(canBuyNum)
        --  self.ui.m_lineLabel:setString('/')
         self.ui.m_limitNum:setVisible(true)
         self.ui.m_limitNum:setString(hasBuyNum..'/'..canBuyNum)
    else
        self.ui.m_numNode:setVisible(false)
         self.ui.m_limitNum:setVisible(false)
    end

    --[[tagType=1，tagValue=new
        tagType=2，tagValue=数值
        tagType=0，tagValue= 空，不显示任何tag]]

    if shopData.tagType == nil or shopData.tagType == "0" then 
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
            if shopData.tagType == "1" then --new 
                self.ui.m_newSpriteBg:setVisible(false)
                self.ui.m_newTagSprite:setVisible(true)
            elseif shopData.tagType == "2" then --数值
                self.ui.m_newSpriteBg:setVisible(true)
                self.ui.m_newTagSprite:setVisible(false)
                self.ui.m_hotPTxt:setString(shopData.tagValue.."%" )
            end
        end
    end
    
  --  self.ui.m_itemNode1:removeAllChildren()
    self.ui.m_itemNumLabel:setString('X' .. shopData:getItemSellPrice())
    local icon = CCLoadSprite:call("createSprite", "ItemMelting_icon_03.png", CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
     CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
    -- -- 显示消耗道具图标
    -- local comumeItemID = shopData:getCurrencyId()
    -- if tonumber(comumeItemID) > 0 then
    --     local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
    --     local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    --     CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
    --     self.ui.m_itemNode1:removeAllChildren()
    --     self.ui.m_itemNode1:addChild(icon)

    --   
    -- end
    --子类展示其他信息
    self:showOther()

     local width =  (self.ui.m_itemNumLabel:getContentSize().width  + 47.5 + 5) /2 
     self.ui.m_pNodePrice:setPositionX(-width)
end

function PropRecyclingShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"PropRecyclingShopCell.ccbi",0,nil,true,
    {"onBuyButtonClick"})
    self.messagePosted = 'on_PropRecycling_shop_buy'
  --  self.ui.m_numNode:setPositionY(-30)
end

function PropRecyclingShopCell:showOther()
    local info = self.m_info
    local itemNumTxt = table.concat({'x',atoi(info.itemNum)})
     self.ui.m_itemNum:setString(itemNumTxt)
    --self.ui.m_numNode:setVisible(false)
    self.ui.m_desLabel:setVisible(false)
end
function PropRecyclingShopCell:checkBuyCondition()
   return self.toScore >= tonumber(self.m_info:getItemSellPrice())  
   -- 
end 
function PropRecyclingShopCell:onBuyButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local shopData = self.m_info
   
    local price = tonumber(shopData:getItemSellPrice())
    local count = PropRecycCtl.m_score
    if count < price then
        LuaController:flyHint("", "", getLang('52045669',tinfo:call('getName')))
    end
    local maxBuyMoney = math.max(1, math.floor(count / price))

    local UnstableShopConfirm = Drequire("game.activity.PropRecycling.PropRecyclingShopConfirm")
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

    params.id = shopData:getShopTargetId()
    params.iconNum = shopData.itemNum

    local view = UnstableShopConfirm:create(params)
    PopupViewController:addPopupView(view)
end

return PropRecyclingShopCell