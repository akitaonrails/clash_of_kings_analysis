-- @Author:fenghaibin 
-- @Date: 2020-07-06
-- @Description: 新日进斗金主页面CELL

local BuyPackgeDailyNewCell = class("BuyPackgeDailyNewCell", function() return cc.Layer:create() end)
BuyPackgeDailyNewCell.__index =  BuyPackgeDailyNewCell

local iconCellWidth = 70
local cellOffset = 10
local dialogTbl = {"9461275","9461276","9461277","9461278","9461279"}
local actiBuyDiaTbl = {"50002001","50002002","50002003","50002004"}

function BuyPackgeDailyNewCell:create(viewSize, info)
    local cell = BuyPackgeDailyNewCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"BuyPackgeDailyNewCell.ccbi",0,viewSize,true,
        { "onClickBtnBuy","onBtnRight","onBtnLeft" })
    cell.ctl = require("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyMgr").getInstance(info.actId)
    if cell:initCell() then
        return cell
    end
    return false
end

function BuyPackgeDailyNewCell:initCell()
    self:initOffset()
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
    
    self.ui.m_btnBuyTxt:setString(getLang("169108"))
    self.ui.m_btnRight:setSwallowsTouches(true)
    self.ui.m_btnLeft:setSwallowsTouches(true)
    return true
end

function BuyPackgeDailyNewCell:refreshCell( info, idx )
    self.info = info.infoData
    if table.isNilOrEmpty( self.info ) then
        return
    end
    self.myLevel = atoi(self.ctl.m_data.myLevel)
    self.maxLevel = atoi(self.ctl.m_data.maxLevel)
    self.infoLevel = atoi(self.info.level)
    self.ui.m_headText:setString(getLang(dialogTbl[self.infoLevel+1]))
    self.exchangeId = self.info.exchangeId
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(self.exchangeId)
    local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)  -- 支付价格
    if self.myLevel > self.infoLevel then
        self.ui.m_pLabelPrice:setString( getLang(""))
        self.ui.m_btnBuyTxt:setVisible(true)
        self.ui.m_timeBuyLabel:setString("")
        self.ui.m_btnBuy:setEnabled(false)
        if self.payButton then 
            self.payButton:setString("",false)
        end 
    else
        self.ui.m_btnBuyTxt:setVisible(false)
        self.ui.m_pLabelPrice:setString(newPrice)

        if self.payButton then 
            self.payButton:setString( math.ceil(tonumber(itemData.dollar or 0)))
        end 

        if self.infoLevel > 0 then
            self.ui.m_timeBuyLabel:setString(getLang(actiBuyDiaTbl[self.infoLevel]))
        end
    end
    -- self.ui.m_superNode:setVisible(self.maxLevel == self.infoLevel)
    if self.maxLevel ~= self.infoLevel then
        self.ui.m_superNode:setVisible(false)
        self.ui.m_timeBuyLabel:setColor(cc.c3b(86, 122, 168))
    else
        self.ui.m_superNode:setVisible(true)
        self.ui.m_timeBuyLabel:setColor(cc.c3b(168, 146, 86))
    end

    self:refreshItems()
end

function BuyPackgeDailyNewCell:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function BuyPackgeDailyNewCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function BuyPackgeDailyNewCell:update( dt )
    if table.isNilOrEmpty( self.info ) then
        return
    end
    if self.myLevel == atoi(self.info.level) then
        local nowtime = getTimeStamp()
        local nextBuyTime = tonumber(self.ctl.m_data.nextBuyTime) / 1000
        if nextBuyTime < nowtime then
            self.ui.m_timeBuyLabel:setVisible( false )
            self.ui.m_btnBuy:setEnabled( true )
        else
            local leftTime = format_time(nextBuyTime - nowtime)
            self.ui.m_timeBuyLabel:setString(getLang("50002000", leftTime))
            self.ui.m_timeBuyLabel:setVisible( true )
            self.ui.m_btnBuy:setEnabled( false )
        end
    end
    if self.scrollView then
        local offset = self.scrollView:getContentOffset()
        local contentSize = self.scrollView:getContentSize()
        local oneItemWidth = iconCellWidth + cellOffset
        self.ui.m_arrowLeftSpr:setVisible(offset.x < -iconCellWidth)
        local right_x = -contentSize.width + self.itemNodeSize.width + iconCellWidth
        self.ui.m_arrowRightSpr:setVisible(not (offset.x < right_x))
    end
end

function BuyPackgeDailyNewCell:onBtnRight( pSender, event )
    if self.scrollView then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        local offset = self.scrollView:getContentOffset()
        local viewSize = self.scrollView:getViewSize()
        local contentSize = self.scrollView:getContentSize()
        local oneItemWidth = iconCellWidth + cellOffset
        local afterOffset_x = oneItemWidth * (math.ceil(offset.x/oneItemWidth) - 1)
        local maxOffsetW = viewSize.width - contentSize.width
        if afterOffset_x > maxOffsetW then
            self.scrollView:setContentOffset(cc.p(afterOffset_x, 0))
        else
            self.scrollView:setContentOffset(cc.p(maxOffsetW, 0))
        end
    end
end

function BuyPackgeDailyNewCell:onBtnLeft( pSender, event )
    if self.scrollView then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        local offset = self.scrollView:getContentOffset()
        local contentSize = self.scrollView:getContentSize()
        local oneItemWidth = iconCellWidth + cellOffset
        local afterOffset_x = oneItemWidth * (math.floor(offset.x/oneItemWidth) + 1)
        if afterOffset_x > 0 then
            self.scrollView:setContentOffset(cc.p(0, 0))
        else
            self.scrollView:setContentOffset(cc.p(afterOffset_x, 0))
        end
    end
end

function BuyPackgeDailyNewCell:refreshItems()
    -- 奖励物品
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(self.exchangeId)
    self.ui.m_itemNode:removeAllChildren()
    if not table.isNilOrEmpty( itemData ) then
        local p_arr = string.splitNSep( itemData.item, "|;" )
        local itemBlingNum = 0
        if itemData.para3 then 
            itemBlingNum = tonumber(itemData.para3) 
        end
        local rewardData = {}
        local exchangeReward = self.ctl.m_exchangeReward
        for k,v in ipairs(p_arr) do
            local isItemBling = false
            if itemBlingNum and k <= itemBlingNum then 
                isItemBling = true
            end
            local data = {
                type = v[3] and tonumber(v[3]) or 0,
                itemId = tostring(v[1]),
                num = tostring(v[2]),
                -- isBling = isItemBling
            }
            if self.maxLevel == self.infoLevel 
            and not table.isNilOrEmpty(exchangeReward) 
            and not string.isNilOrEmpty(exchangeReward[v[1]]) then
                data.num = exchangeReward[v[1]]
                data.__added = true
                data.isBling = true
            end
            table.insert(rewardData,data)
        end
        local rewardNum = #rewardData
        local viewSize = self.ui.m_itemNode:getContentSize()
        local scrollView = cc.ScrollView:create()
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        local c_w = rewardNum * (iconCellWidth + cellOffset)
        viewSize.width = math.min(self.itemNodeSize.width,c_w)
        scrollView:setViewSize(viewSize)
        scrollView:setContentSize(cc.size(c_w,viewSize.height))
        for i, reward in pairs(rewardData) do
            local itemNode = self:createItemNode(reward)
            local x = cellOffset + iconCellWidth * 0.5 + (i-1) * (iconCellWidth + cellOffset)
            local y = self.itemNodeSize.height * 0.5
            itemNode:setPosition(cc.p(x, y))
            scrollView:addChild(itemNode)
        end
        self.ui.m_itemNode:setContentSize( viewSize )
        self.ui.m_itemNode:addChild(scrollView)
        self.scrollView = scrollView
    end
end

function BuyPackgeDailyNewCell:createItemNode(reward)
    local baseNode = cc.Node:create()
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
    bg:setScaleX(-1)
    bg:setScaleY(0.8)
    bg:setAnchorPoint(ccp(1, 0))
    bg:setColor(cc.c3b(0,0,0))
    bg:setPosition(ccp(-iconCellWidth / 2, -iconCellWidth / 2 + 5))
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
    local labelColor = reward.__added and cc.c3b(132, 233, 170) or cc.c3b(254, 255, 217)
    numLabel:setColor(labelColor)
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth-cellOffset, nil, numLabel, nil, true)
    return baseNode
end

function BuyPackgeDailyNewCell:initOffset()
    self.itemNodeSize = self.ui.m_itemNode:getContentSize()
end

-- 点击购买
function BuyPackgeDailyNewCell:onClickBtnBuy( pSender, event )
	if utils.delayClickBtn( pSender, 2 ) or string.isNilOrEmpty( self.exchangeId ) then
		return
	end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_btnBuy:setEnabled( false )
    LiBaoController.getInstance():callPayment(self.exchangeId)
end

return BuyPackgeDailyNewCell