-- @Author:fenghaibin 
-- @Date: 2019-12-18
-- @Description: 每日好礼V2礼包cell

local integrateDailyRechargeCell_V2 = class("integrateDailyRechargeCell_V2",
    function()
        return cc.Layer:create()
    end
)

local iconCellWidth = 75
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

integrateDailyRechargeCell_V2.__index = integrateDailyRechargeCell_V2
function integrateDailyRechargeCell_V2:create(idx, viewSize)
    local ret = integrateDailyRechargeCell_V2.new()
    Drequire("game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeCell_V2_ui"):create(ret,0,viewSize)
    ret.ctl = Drequire("game.WelfareIntegrate.dailyRecharge.DailyRechargeController").getInstance()
    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = ret.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = ret.ui})
    ret:initOffset()
    return ret
end

function integrateDailyRechargeCell_V2:refreshCell(itemData , idx)
    -- dump(itemData,"integrateDailyRechargeCell_V2:refreshCell+++",10)
    self.itemData = itemData
    self.ui.m_labelBuyLimit:setString(getLang("9200216"))
    if itemData.name ~= nil then 
        self.ui.m_labelName:setString(getLang(itemData.name))
    else
        self.ui.m_labelName:setString(getLang(itemData.titleDialog))
    end
    self.ui.m_labelName:setColor(cc.c3b(175, 146, 93))
     

    -- 奖励物品
    self.ui.m_iconNode:removeAllChildren()
    if itemData.canBuy ~= false then
        local p_arr = string.splitNSep( self.itemData.item, "|;" )
        -- cclog("integrateDailyRechargeCell_V2:refreshCell %s",self.itemData.item)
        local rewardData = {}
        for k,v in ipairs(p_arr) do
            local data = {
                            type = v[3] and tonumber(v[3]) or 0,          
                            itemId = tostring(v[1]),
                            num = tostring(v[2]),
                         }
            table.insert(rewardData,data)
        end
        -- utils.dump( rewardData, "integrateDailyRechargeCell_V2:refreshCell")
        local rewardNum = #rewardData
        local offset = 0
        if rewardNum > 0 then
            offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth - 10
        end
        local cellOffset = 5
        for i, reward in pairs(rewardData) do
            local itemNode = self:createItemNode(reward)
            local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
            local y = self.itemNodeSize.height * 0.5 + offset - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
            itemNode:setPosition(cc.p(x, y))
            self.ui.m_iconNode:addChild(itemNode)
        end
    end
    if  self.payButton then 
        local  bullionPrice = math.ceil(tonumber(itemData.dollar or 0))
        self.payButton:setString(bullionPrice)
    end 
    self.ui.m_CanBuyDes:setVisible( false )
    self.ui.m_labelBought:setVisible( false )
    if itemData.canBuy == false then 
        self.ui.m_labelBought:setString(getLang("169108"))  -- 169108=已购买
        self.ui.m_buyButton:setEnabled( false )
        self.ui.m_labelBought:setVisible( true )
        self.ui.m_bg:setOpacity(200)
        self.ui.m_pLabelPrice:setString(getLang("9200713"))  --9200713=已发放
        if  self.payButton then 
            self.payButton:setString(getLang("9200713"),false)
        end 
        
    elseif itemData.canBuy == true then
        self.ui.m_buyButton:setEnabled( true )
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)  -- 支付价格
     
        self.ui.m_pLabelPrice:setString(newPrice)  --9200713=已发放
    else
        self.ui.m_CanBuyDes:setVisible( true )
        self.ui.m_CanBuyDes:setString(getLang("350455",""))  --350455=购买完前三档每日礼包后可解锁
        self.ui.m_buyButton:setEnabled( false )
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)  -- 支付价格
        self.ui.m_pLabelPrice:setString(newPrice)  --9200713=已发放
    end
end

function integrateDailyRechargeCell_V2:createItemNode(reward)
    local baseNode = cc.Node:create()

    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)

    local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    bg:setContentSize(cc.size(100, 24))
    bg:setPositionY(14-iconCellWidth*0.5)
    baseNode:addChild(bg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth-10, nil, numLabel, nil, true)

    return baseNode
end

function integrateDailyRechargeCell_V2:onEnter()
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function integrateDailyRechargeCell_V2:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function integrateDailyRechargeCell_V2:payFinished()
    -- dump(self.currentPayId, "integrateDailyRechargeCell_V2:payFinished+++ "..self.itemData.id)
    if self.currentPayId then
        self.currentPayId = nil
        self.itemData.canBuy=false
        self:refreshCell(self.itemData, nil) 
    end
end

function integrateDailyRechargeCell_V2:onBuyButtonClick()
    self.currentPayId = self.itemData.id
    LiBaoController.getInstance():callPayment(self.itemData.id)
    -- dump(self.currentPayId,"integrateDailyRechargeCell_V2:onBuyButtonClick+++")
end

--在邮件列表中查看具体购买信息
function integrateDailyRechargeCell_V2:onCheckButtonClick()
    UIComponent:call("onMailClick", nil)
end

function integrateDailyRechargeCell_V2:initOffset()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end 

return integrateDailyRechargeCell_V2


