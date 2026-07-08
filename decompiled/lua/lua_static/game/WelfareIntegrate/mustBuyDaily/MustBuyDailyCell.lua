-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 每日必买cell

local MustBuyDailyCell = class("MustBuyDailyCell", function()
    return CCTableViewCell:new()
end)

local iconCellWidth = 80
local libaoCellWidth = 170
local lineNums = 6

function MustBuyDailyCell:ctor(param)
    -- self.libaoNum = 0
    if param and param.selectIdx then
        self.selectIdx = param.selectIdx
    else
        self.selectIdx = 0
    end
    self.m_selectEvent = utils.getEventClass():new()
    self.m_selectEvent:add(self.refreshSelect,self)

end

function MustBuyDailyCell:create(param)
	-- utils.dump( param,"MustBuyDailyCell:create+++++")
    local cell = MustBuyDailyCell.new(param)
    Drequire("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyCell_ui"):create(cell)
    cell.ctl = require("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyMgr").getInstance()
    cell:initOffset()
    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = cell.ui.m_pNodePriceRoot ,hideNodeName = "m_pNodePriceRoot",parent = cell.ui})
    cell:refresh(param)
   
    
    return cell
end

function MustBuyDailyCell:refresh(param)
    -- utils.dump( param, "MustBuyDailyCell:refresh~~~~~~~~~~~" )
    local tv = tolua.cast(self.ui.m_tableView, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(view, idx) end, cc.TABLECELL_SIZE_AT_INDEX)

    self.selectIdx = 0
    self.libaoNum = 0
    self.cellDay = tonumber(param.index) + 1

    self:refreshView()
    self:setRwdShow(false)

    self.ui.m_whichDayTxt:setString(getLang("9800231",self.cellDay))
    self.maxOffset = self.ui.m_tableView:maxContainerOffset()
    self.minOffset = self.ui.m_tableView:minContainerOffset()
end

function MustBuyDailyCell:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local cell = Drequire("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyLiabaoCell"):create(idx, self.m_selectEvent, self.ui.m_btnTableViewBg)

    local function selectCb(itemId)
        return self.selectIdx == tonumber(itemId)
    end

    cell:refreshCell(self.m_libaoData[index], idx, selectCb)
    return cell
end

function MustBuyDailyCell:refreshSelect(tbl)
    -- utils.dump( tbl, "refreshSelect+++++++++++" )
    local tblIndex = tonumber(tbl.index) + 1
    self.selectIdx = tonumber(tbl.index)
    if self.m_info then 
        self.m_info.selectIdx = self.selectIdx
    end

    local selectLibaoData = self.m_libaoData[tblIndex]
    if table.isNilOrEmpty( selectLibaoData ) then return end
    -- 奖励物品
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(selectLibaoData.exchangeId)
    self.ui.m_itemNode:removeAllChildren()
    if not table.isNilOrEmpty( itemData ) then
        local p_arr = string.splitNSep( itemData.item, "|;" )
        local itemBlingNum = 0
        if itemData.para3 then 
            itemBlingNum = tonumber(itemData.para3) 
        end
        local rewardData = {}
        for k,v in ipairs(p_arr) do
            local isItemBling = false
            if itemBlingNum and k <= itemBlingNum then 
                isItemBling = true
            end
            local data = {
                            type = v[3] and tonumber(v[3]) or 0,
                            itemId = tostring(v[1]),
                            num = tostring(v[2]),
                            isBling = isItemBling
                         }
            table.insert(rewardData,data)
        end
        
        local rewardNum = #rewardData
        local cellOffset = 10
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

        self.ui.m_limitTxt:setString(getLang("9800232",selectLibaoData.alreadyBuyTimes,selectLibaoData.allBuyTimes))
        local buyTimes = tonumber(selectLibaoData.alreadyBuyTimes)
        local allTimes = tonumber(selectLibaoData.allBuyTimes)
        if buyTimes < allTimes then
            if self.ctl:isCanBuyDay(self.cellDay) then
                self.ui.m_btnBuy:setEnabled(true)
            else
                self.ui.m_btnBuy:setEnabled(false)
            end
            -- 价格
            local _oldPrice = LuaController:call("getDollarString", itemData.oldprice, "")
            local _newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
            self.ui.m_nowPrice:setString(_newPrice)
            self.ui.m_oldPrice:setString(_oldPrice)
            self.ui.m_nowPrice:setVisible( true )
            self.ui.m_oldPrice:setVisible( true )
            self.ui.m_lineSpr:setVisible( true )
            self.ui.m_buyAllTxt:setVisible( false )

            if self.payButton then 
                local bullionPrice = math.ceil(atoi(itemData.dollar or 0))
                self.payButton:setString(bullionPrice)
            end 

            
        else
            self.ui.m_btnBuy:setEnabled(false)
            self.ui.m_buyAllTxt:setVisible( true )
            self.ui.m_nowPrice:setVisible( false )
            self.ui.m_oldPrice:setVisible( false )
            self.ui.m_lineSpr:setVisible( false )
            if  self.payButton then 
                self.payButton:setString("",false)
                self.payButton:setVisible( false )
            end 
        end
    end
end

function MustBuyDailyCell:refreshView( )
    self.ui.m_lineSpr:setVisible( false )
    self.ui.m_buyAllTxt:setVisible( false )

    local index = tostring(self.cellDay - 1)
    local data = self.ctl.m_data.exchangeArray[self.cellDay]
    if not table.isNilOrEmpty( data ) then
        self.m_libaoData = data[index]
        table.sort( self.m_libaoData, function ( a,b )
            local itemData1 = LiBaoController.getInstance():getGoldExchangeItemById(a.exchangeId)
            local itemData2 = LiBaoController.getInstance():getGoldExchangeItemById(b.exchangeId)
            return itemData1.dollar < itemData2.dollar and true or false
        end )

        self.libaoNum = #self.m_libaoData
        self.ui:setTableViewDataSource("m_tableView", self.m_libaoData)
        self.m_selectEvent:emit({["index"] = self.selectIdx})
    end

    if self.libaoNum <= 3 then
        self.ui.m_picRight:setVisible( false )
        self.ui.m_picLeft:setVisible( false )
        self.ui.m_btnRight:setEnabled( false )
        self.ui.m_btnLeft:setEnabled( false )
    else
        self.ui.m_picRight:setVisible( true )
        self.ui.m_picLeft:setVisible( true )
        self.ui.m_btnRight:setEnabled( true )
        self.ui.m_btnLeft:setEnabled( true )
    end
end

function MustBuyDailyCell:setRwdShow( isShow )
    self.ui.m_itemNode:setVisible( isShow )
end

function MustBuyDailyCell:createItemNode(reward)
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

function MustBuyDailyCell:initOffset()
    self.itemNodeSize = self.ui.m_itemNode:getContentSize()
end

function MustBuyDailyCell:onBtnRight()
    local curOffset = self.ui.m_tableView:getContentOffset()

    if self.selectIdx < self.libaoNum - 1 then
        self.selectIdx = self.selectIdx + 1
        local cellOffsetX = - libaoCellWidth * (self.selectIdx - 2)
        if cellOffsetX < curOffset.x and cellOffsetX >= self.minOffset.x then
            self.ui.m_tableView:setContentOffsetInDuration(cc.p(cellOffsetX, curOffset.y), 0.5)
        end
        self.m_selectEvent:emit({["index"] = self.selectIdx})
    else
        self.ui.m_tableView:setContentOffset(cc.p(self.minOffset.x - 30, curOffset.y))
        self.ui.m_tableView:setContentOffsetInDuration(cc.p(self.minOffset.x, curOffset.y), 1)    
    end
end

function MustBuyDailyCell:onBtnLeft()
    local curOffset = self.ui.m_tableView:getContentOffset()
    if self.selectIdx > 0 then
        self.selectIdx = self.selectIdx - 1
        local cellOffsetX = - libaoCellWidth * self.selectIdx
        if cellOffsetX > curOffset.x and cellOffsetX <= self.maxOffset.x  then
            self.ui.m_tableView:setContentOffsetInDuration(cc.p(cellOffsetX, curOffset.y), 0.5)
        end
        self.m_selectEvent:emit({["index"] = self.selectIdx})
    else
        self.ui.m_tableView:setContentOffset(cc.p(self.maxOffset.x + 30, curOffset.y))
        self.ui.m_tableView:setContentOffsetInDuration(cc.p(self.maxOffset.x, curOffset.y), 1) 
    end
end

-- 点击购买
function MustBuyDailyCell:onClickBtnBuy( )
    if self.ctl:isCanBuyDay(self.cellDay) and self.m_libaoData then
        local exchangeData = self.m_libaoData[self.selectIdx + 1]
        if exchangeData then
            self.ui.m_btnBuy:setEnabled(false)
            LiBaoController.getInstance():callPayment(exchangeData.exchangeId)
        end
    end
end

-- 购买后刷新
function MustBuyDailyCell:refreshIAP(ref)
    self.ctl:reqData()
end

function MustBuyDailyCell:onEnter()
    registerScriptObserver(self, self.refreshView, "MustBuyDailyView_refresh")
    registerScriptObserver(self, self.refreshIAP, PAYMENT_COMMAND_RETURN)
end

function MustBuyDailyCell:onExit()
    unregisterScriptObserver(self, "MustBuyDailyView_refresh")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

return MustBuyDailyCell