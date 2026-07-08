local MonthCardShowView = class("MonthCardShowView", 
    function() 
        return PopupBaseView:create()
    end
)
MonthCardShowView.__index = MonthCardShowView

local MonthCardShowItemCell = Drequire("game.LiBao.MonthCard.MonthCardShowItemCell")
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function MonthCardShowView:create(itemData,bIsXuFei)
    -- body
    local view = MonthCardShowView.new()
    -- view:setTitleName(getLang("9401189"))   --9401189=金币许愿池
    Drequire("game.LiBao.MonthCard.MonthCardShowView_ui"):create(view, 0)
    if view:initView(itemData,bIsXuFei) then
        return view
    end
end

function MonthCardShowView:initView(itemData,bIsXuFei)
    
    local size =     self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))

    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
    -- 初始化数据
    -- dump(itemData,"MonthCardShowView:initView+++",10)
    -- dump(bIsXuFei,"MonthCardShowView:initView2+++",10)
    self.bIsXuFei = bIsXuFei
    -- self:registerTouchFuncs()
    self.itemData = itemData
    self:setHDPanelFlag(true)
    local goldItemData = self.itemData.data[1].goldItem
    local monthData = self.itemData.data[1].monthData
    self.ui.m_titleLabel:setString(getLang(goldItemData.name))

    -- registerTouchHandler(self.ui.m_viewLayer)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_viewLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_viewLayer:setTouchEnabled(true)
    self.ui.m_viewLayer:setSwallowsTouches(true)

    self.monthLevelSwitch = CCCommonUtilsForLua:isFunOpenByKey("monthlypack_level")
    self.ui.m_immedLabel:setString(getLang("350112"))
    self.ui.m_immedName:setString(getLang("350126"))
    self.ui.m_immedNum:setString("X" .. CC_CMDITOA(monthData.power))
    self.ui.m_immedNode:setVisible(self.monthLevelSwitch)

    self.commonShow = false
    if self.itemData.canReward or #self.itemData.data == 1 then
        self:showCommonView()
    else
        self:showTabView()
    end
    return true 
end

function MonthCardShowView:onEnter()
    -- dump("MonthCardShowView:onEnter() ~~~~~~~~~~~~~~~~ ")
    -- registerScriptObserver(self, self.onGetWishResult, GoldVowController.getWishKey)
    -- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function MonthCardShowView:onExit()
    -- dump("MonthCardShowView:onExit() ~~~~~~~~~~~~~~~~ ")
    -- unregisterScriptObserver(self, GoldVowController.getWishKey)
    -- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end


function MonthCardShowView:onTouchBegan(x, y)
    -- dump("MonthCardShowView:onTouchBegan ~~~~~~~~~~")
    self.touchType = nil
    if not touchInside(self.ui.m_viewNode, x, y) then
        self.touchType = -1
        return true
    elseif not touchInside(self.ui.m_infoList, x, y) then
        return true
    else
        return false
    end
end

function MonthCardShowView:onTouchMoved(x, y)
    -- dump("MonthCardShowView:onTouchMoved ~~~~~~~~~~")

end

function MonthCardShowView:onTouchEnded(x, y)
    -- dump("MonthCardShowView:onTouchEnded ~~~~~~~~~~")
    if self.touchType == -1 and not touchInside(self.ui.m_viewNode, x, y) then
        self:onClickCloseBtn()
    end
end

function MonthCardShowView:onGetWishResult()
    -- dump(" getcallback data")
end

function MonthCardShowView:update(dt)
end

function MonthCardShowView:onClickCloseBtn()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removeLastPopupView")
end

function MonthCardShowView:createNoramlShowView(reward, monthData)
    -- body
    local cellSize = MonthCardShowItemCell.getCellSize()
    self.m_scrollContainer:removeAllChildren()
    reward = clone(reward) 
    if self.monthLevelSwitch then
        if #monthData.coin > 0 then
            local data = monthData.coin[1]
            local num = monthData.mCount ~= 0 and atoi(data.num) / monthData.mCount or 0
            table.insert(reward, 1, { type = 7, value = {id = data.id, num = math.floor(num)} })
        end

        if atoi(monthData.exp) > 0 then
            table.insert(reward, 1, { type = MONTHCARD_EXP_TYPE, value = monthData.exp })
        end
    end
    local rewardNum = #reward
    for i = 1, rewardNum do
        local data = LibaoCommonFunc.setRewardToItemData(reward[i])
        local cell = MonthCardShowItemCell.new({itemData = data})
        self.m_scrollContainer:addChild(cell)
        cell:setPositionY(cellSize.height * (rewardNum - i))
    end
    local height = cellSize.height * rewardNum
    self.m_scrollView:setContentSize(cc.size(cellSize.width, height))

    local listViewSize = self.ui.m_infoList:getContentSize()
    if height > listViewSize.height then
        self.m_scrollView:setContentOffset(cc.p(0, listViewSize.height - height))
    else
        self.m_scrollView:setContentOffset(cc.p(0, listViewSize.height - height))
        self.m_scrollView:setTouchEnabled(false)
    end
end

function MonthCardShowView:createScrollview()
    self.ui.m_desLabel:setString(getLang("9400842"))

    if self.ui.m_belowNode:isVisible() then
        -- 如果下方显示，则将m_infoList减少高度
        local size = self.ui.m_infoList:getContentSize()
        self.ui.m_infoList:setContentSize(cc.size(size.width, size.height - 80))
    end

    if self.monthLevelSwitch and self.commonShow == false then
        self.ui.m_immedNode:setPositionY(195.0)
        self.ui.m_TipNode:setPositionY(25)
        self.ui.m_infoList:setPositionY(self.ui.m_infoList:getPositionY() - 160)
        local size = self.ui.m_infoList:getContentSize()
        self.ui.m_infoList:setContentSize(cc.size(size.width, size.height - 160))
    end

    -- 基本信息描述滑动
    local listViewSize = self.ui.m_infoList:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(listViewSize)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.ui.m_infoList:addChild(scrollView)
    self.m_scrollView = scrollView
    self.m_scrollContainer = scrollView:getContainer()
end

-- 展示月卡的物品信息
function MonthCardShowView:showCommonView()
    self.commonShow = true

    local offsetHeight = self.ui.m_tagNode:getContentSize().height
    self.ui.m_tagNode:setVisible(false)
    self.ui.m_belowNode:setVisible(false)

    if self.monthLevelSwitch == false then
        self.ui.m_TipNode:setPositionY(self.ui.m_TipNode:getPositionY() + offsetHeight)
        self.ui.m_infoList:setPositionY(self.ui.m_infoList:getPositionY() + offsetHeight)
        local size = self.ui.m_infoList:getContentSize()
        self.ui.m_infoList:setContentSize(cc.size(size.width, size.height+offsetHeight))
    end
    -- addTestLayerColor(self.ui.m_infoList)
    -- 9400842=购买后每天可获得

    local reward = {}
    local goldItemData = self.itemData.data[1].goldItem
    local monthData = self.itemData.data[1].monthData
    -- 可领奖的或者只有一个的，展示所有物品列表
    if monthData.options then
        if self.itemData.canReward and monthData.index then
            reward = monthData.options[monthData.index]
            self:createScrollview()
            self:createNoramlShowView(reward, monthData)
        else
            -- 创建组合月卡
            self.ui.m_belowNode:setVisible(true)
            self:createScrollview()
            self:createGroupCardView(self.itemData.data[1], monthData)
            local label = LuaController:call("getDollarString", goldItemData.dollar, goldItemData.product_id)
           -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, label)
            self.ui.m_pLabelPrice:setString(label)
            if  self.payButton then 
                local  bullionPrice = math.ceil(tonumber(goldItemData.dollar or 0))
                self.payButton:setString(bullionPrice)
            end 
        end
    else
        reward = monthData.rewards
        self:createScrollview()
        self:createNoramlShowView(reward, monthData)
    end
end

function MonthCardShowView:showTagView(index)
    if index < 1 or index > 3 then
        return
    end

    if not self.itemData.data[index] then
        return
    end

    local reward = {}
    local goldItemData = self.itemData.data[index].goldItem
    local monthData = self.itemData.data[index].monthData
    -- 可领奖的或者只有一个的，展示所有物品列表
    if monthData.options then
        if monthData.mBuy == false then
            reward = monthData.options[monthData.index]
            self:createGroupCardView(self.itemData.data[index], monthData)
        else
            return
        end
    else
        reward = monthData.rewards
        self:createNoramlShowView(reward, monthData)
    end
    local label = LuaController:call("getDollarString", goldItemData.dollar, goldItemData.product_id)
   -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, label)

    self.ui.m_pLabelPrice:setString(label)
    if  self.payButton then 
        local  bullionPrice = math.ceil(tonumber(goldItemData.dollar or 0))
        self.payButton:setString(bullionPrice)
    end 

    self.ui.m_immedNum:setString("X" .. CC_CMDITOA(monthData.power))
end

-- 展示3个页面的月卡信息
function MonthCardShowView:showTabView()
    -- dump(self.itemData, "MonthCardShowView:showTabView+++",10)
    self.ui.m_tagNode:setVisible(true)
    self.ui.m_belowNode:setVisible(true)
    self.ui.m_meantimeLabel:setString(getLang("9480105"))
    self:createScrollview()

    local tabNum = #self.itemData.data
    local width = self.ui.m_tagNode:getContentSize().width / tabNum
    for i = 1, 3 do
        local btn = self.ui["m_btnTab_"..i]
        if i <= tabNum then
            btn:setVisible(true)
            btn:setPreferredSize(cc.size(width, 56))
            btn:setPositionX(width*(tabNum - i + 0.5))
            CCCommonUtilsForLua:setButtonTitle(btn, getLang(tostring(9000022 + i)))
        else
            btn:setVisible(false)
        end
    end
    if tabNum == 2 then
        self.ui.m_btnIntervalLine1:setPositionX(258)
        self.ui.m_btnIntervalLine2:setVisible(false)
    end
    if self.bIsXuFei then
        local num = tabNum
        for i = 1, tabNum do
            local monthData = self.itemData.data[i].monthData
            -- 可领奖的或者只有一个的，展示所有物品列表
            if  monthData.continuation ~= "" then
                num = i
                break
            end
        end
        self:tabChange(num)
    else
        self:tabChange(tabNum)
    end
end

function MonthCardShowView:onClickBtn1()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:tabChange(1)
end

function MonthCardShowView:onClickBtn2()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:tabChange(2)
end

function MonthCardShowView:onClickBtn3()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:tabChange(3)
end

function MonthCardShowView:tabChange(index)
    local monthData = self.itemData.data[index].monthData
    self.ui.m_buyButton:setEnabled(true)
    -- 可领奖的或者只有一个的，展示所有物品列表
    if self.bIsXuFei and monthData.continuation == "" then
        self.ui.m_buyButton:setEnabled(false)
    end
    if index < 1 or index > 3 then
        return
    end
    if self.m_curIndex == index then
        return
    end

    self.m_curIndex = index
    for i = 1, 3 do 
        if i == index then
            -- 选中页面
            self.ui["m_btnTab_"..i]:setEnabled(false)
        else
            self.ui["m_btnTab_"..i]:setEnabled(true)
        end
    end

    self:showTagView(index)
end

-- 购买组合月卡
function MonthCardShowView:onBuyGroupMonthCard(data)
    local goldItemData = data.goldItem
    local monthData = data.monthData
    -- 可领奖的或者只有一个的，展示所有物品列表
    if monthData.options and monthData.mBuy == false then
        local groupIndex = data.selectGroupIndex or LibaoCommonFunc.getGroupIndexById(monthData.mItemId)
        dump(groupIndex, "groupIndex is: ")
        LibaoCommonFunc.setGroupIndexById(monthData.mItemId, groupIndex)
        LuaController:call("callPayment", monthData.mItemId, groupIndex-1)

        PopupViewController:call("removePopupView", self)
    end
end

-- 购买月卡
function MonthCardShowView:onBuyButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if #self.itemData.data > 1 then
        -- N档月卡
        if self.m_curIndex and self.m_curIndex >= 1 and self.m_curIndex <= #self.itemData.data then
            local data = self.itemData.data[self.m_curIndex]
            if data.monthData.options and data.monthData.mBuy == false then
                -- 组合月卡
                self:onBuyGroupMonthCard(data)
            else
                -- 普通月卡
                dump("data.goldItem.id is: "..tostring(data.goldItem.id))
                LiBaoController.getInstance():callPayment(data.goldItem.id, 6)
                PopupViewController:call("removePopupView", self)
            end
        end
    else
        self:onBuyGroupMonthCard(self.itemData.data[1])
    end
end

-- 创建组合月卡显示
function MonthCardShowView:createGroupCardView(data, monthData)
    data = clone(data)
    if self.monthLevelSwitch then
        if #monthData.coin > 0 then
            local data = monthData.coin[1]
            local num = monthData.mCount ~= 0 and atoi(data.num) / monthData.mCount or 0
            table.insert(data, 1, { type = 7, value = {id = data.id, num = num} })
        end

        if atoi(monthData.exp) > 0 then
            table.insert(data, 1, { type = MONTHCARD_EXP_TYPE, value = monthData.exp })
        end
    end

    local listViewSize = self.ui.m_infoList:getContentSize()
    local cell = Drequire("game.LiBao.MonthCard.MonthCardNewGroupListCell").new(data, listViewSize)
    local cellSize = cell:getContentSize()
    self.m_scrollContainer:removeAllChildren()
    self.m_scrollContainer:addChild(cell)
    local offset = 0
    cell:setPositionY(offset)
    local height = cellSize.height + offset
    self.m_scrollView:setContentSize(cc.size(cellSize.width, height))
    if cellSize.height > listViewSize.height then
        self.m_scrollView:setContentOffset(cc.p(0, listViewSize.height - height))
    else
        self.m_scrollView:setContentOffset(cc.p(0, listViewSize.height - height))
        self.m_scrollView:setTouchEnabled(false)
    end
end





return MonthCardShowView







 