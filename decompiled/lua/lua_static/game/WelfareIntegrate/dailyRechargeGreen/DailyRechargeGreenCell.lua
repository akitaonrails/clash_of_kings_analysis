-- @Author:fenghaibin 
-- @Date: 2020-03-27
-- @Description: 每日礼包组 礼包cell

local DailyRechargeGreenCell = class("DailyRechargeGreenCell",
    function()
        return cc.Layer:create()
    end
)

local iconCellWidth = 75
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

DailyRechargeGreenCell.__index = DailyRechargeGreenCell
function DailyRechargeGreenCell:create(idx, viewSize, callback)
    local ret = DailyRechargeGreenCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"DailyRechargeGreenCell.ccbi",0,viewSize,true,
    {"onBuyButtonClick"})
    ret.ctl = require("game.WelfareIntegrate.dailyRechargeGreen.DailyRechargeGreenMgr").getInstance()


    ret:initView()
    ret.callback = callback
    return ret
end

function DailyRechargeGreenCell:initView()
 
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice,hideNodeName = "m_pLabelPrice",parent = self.ui})
    
end 
function DailyRechargeGreenCell:refreshCell(itemData, idx, isRotate)
    self.curIdx = idx
    self.itemData = itemData
    if itemData.name ~= nil then 
        self.ui.m_labelName:setString(getLang(itemData.name))
    else
        self.ui.m_labelName:setString(getLang(itemData.titleDialog))
    end
    
    -- if not self.payButton then
    --     self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice,hideNodeName = "m_pLabelPrice",parent = self.ui})
    -- end 
   

    self.ui.m_labelName:setColor(cc.c3b(175, 146, 93))
    if isRotate then
        self:rotateCell()
    end
    self:refreshItems(self.itemData)

    self.ui.m_CanBuyDes:setVisible( false )
    self.ui.m_labelBought:setVisible( false )
    if itemData.canBuy == false then 
        self.ui.m_labelBought:setString(getLang("9440329"))  -- 9440329=已购买完毕
        self.ui.m_buyButton:setVisible( false )
        self.ui.m_labelBought:setVisible( true )
        self.ui.m_bg:setOpacity(200)
    elseif itemData.canBuy == true then
        self.ui.m_buyButton:setEnabled( true )
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)  -- 支付价格
        --CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, newPrice)
        self.ui.m_pLabelPrice:setString(newPrice)
        if  self.payButton then 
            local  bullionPrice = math.ceil(tonumber(itemData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 
    end
end

function DailyRechargeGreenCell:refreshItems(itemData)
    -- 奖励物品
    self.ui.m_iconNode:removeAllChildren()
    if itemData.canBuy ~= false then
        local p_arr = string.splitNSep( self.itemData.item, "|;" )
        local rewardData = {}
        for k,v in ipairs(p_arr) do
            local data = {
                            type = v[3] and tonumber(v[3]) or 0,          
                            itemId = tostring(v[1]),
                            num = tostring(v[2]),
                         }
            table.insert(rewardData,data)
        end
        local cellOffset = 5
        local rewardNum = #rewardData
        local offset = 0
        if rewardNum > 0 then
            offset = math.floor((rewardNum -1)/lineNums) * (iconCellWidth + cellOffset)
        end
        local pos_y = self.ui.m_iconNode:getPositionY()
        for i, reward in pairs(rewardData) do
            local itemNode = self:createItemNode(reward)
            local x = iconCellWidth * 0.5 + (i-1) % lineNums * (iconCellWidth + cellOffset)
            local y = 22 + offset - math.floor((i - 1)/lineNums) * (iconCellWidth + cellOffset)
            itemNode:setPosition(cc.p(x, y))
            self.ui.m_iconNode:addChild(itemNode)
        end
    end
end

function DailyRechargeGreenCell:createItemNode(reward)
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

function DailyRechargeGreenCell:onEnter()
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
end

function DailyRechargeGreenCell:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function DailyRechargeGreenCell:payFinished()
    if self.currentPayId then
        self.callback(self.curIdx)
        self.currentPayId = nil
    end
end

function DailyRechargeGreenCell:onBuyButtonClick(pSender)
    if utils.delayClickBtn( pSender, 2 ) then
		return
    end
    if self:isCanBuy() then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        self.currentPayId = self.itemData.id
        LiBaoController.getInstance():callPayment(self.itemData.id)
    end
end

function DailyRechargeGreenCell:isCanBuy()
    if self.itemData and self.itemData.canBuy then
        local exchangeArrayData = self.itemData._exchangeArrayData
        if exchangeArrayData then
            local group = exchangeArrayData.group
            local index = exchangeArrayData.index
            if group and index and exchangeArrayData.nowBuyTimes == "0" then
                if index == "0" then
                    return true
                else
                    local pre_index = tonumber(index) - 1
                    local pre_data = self.ctl:getExchangeArrayData(group, tostring(pre_index))
                    if pre_data and pre_data.nowBuyTimes == "1" then
                        return true
                    end
                end
            end
        end 
    end
    return false
end

function DailyRechargeGreenCell:rotateCell()
    local duration = 0.75
    local ro1 = cc.RotateTo:create(duration, cc.vec3(100,0,0))
    local function actionCallback()
        local ro2 = cc.RotateTo:create(0, cc.vec3(0,0,0))
        local seq2 = cc.Sequence:create(ro2)
        self.ui.m_rootNode:runAction(seq2)
        self.callback(-1)
    end
    local func = cc.CallFunc:create(actionCallback)
    local seq1 = cc.Sequence:create(ro1, func)
    self.ui.m_rootNode:runAction(seq1)
end 

return DailyRechargeGreenCell


