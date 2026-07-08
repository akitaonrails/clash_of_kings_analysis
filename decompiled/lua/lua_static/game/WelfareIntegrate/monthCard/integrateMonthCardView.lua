local integrateMonthCardView = class("integrateMonthCardView", function()
    return cc.Layer:create()
end)

function integrateMonthCardView:create(viewSize)
    local view = integrateMonthCardView.new()
    Drequire("game.WelfareIntegrate.monthCard.integrateMonthCardView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end


function integrateMonthCardView:initView(viewSize)
    -- dump(" integrateMonthCardView:initView() ~~~~~~~~~~~~~")
    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
    self.ui.m_lblDes:setString(getLang("101021"))
    self.ui.m_tuikuanTxt:setString(getLang("180089"))
    self.new_weeklycard = CCCommonUtilsForLua:isFunOpenByKey("new_weeklycard")
    self:initExtra()
    self:initDataView()
    return true
end

function integrateMonthCardView:initExtra()
    self.monthLevelSwitch = CCCommonUtilsForLua:isFunOpenByKey("monthlypack_level")
    self.ui.m_extraNode:setVisible(self.monthLevelSwitch)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_powerBtn, getLang("350105"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_expBtn, getLang("350106"))
    self.ui.m_pSalesBarPower:setScaleX(0)
    self.ui.m_pSalesBarExp:setScaleX(0)
    self:updateExtra()
end

function integrateMonthCardView:updateExtra()
    local exp = MonthCardController.getInstance():getMonthExp()
    local power = MonthCardController.getInstance():getMonthPower()

    self.ui.m_powerLv:setString("Lv." .. atoi(power.level))
    self.ui.m_expLv:setString("Lv." .. atoi(exp.level))
    
    local cur = atoi(power.cur)
    local max = atoi(power.max)
    local percent = max ~= 0 and cur / max or 0
    percent = percent < 1 and percent or 1
    if percent == 1 then cur = max end
    
    local scaleTo = cc.ScaleTo:create(0.8, percent, 1)
    self.ui.m_pSalesBarPower:stopAllActions()
    self.ui.m_pSalesBarPower:runAction(scaleTo)
    self.ui.m_powerTxt:setString(CC_CMDITOA(cur) .. "/" .. CC_CMDITOA(max))

    local cur = atoi(exp.cur)
    local max = atoi(exp.max)
    local percent = max ~= 0 and cur / max or 0
    percent = percent < 1 and percent or 1
    if percent == 1 then cur = max end
    
    local scaleTo = cc.ScaleTo:create(0.8, percent, 1)
    self.ui.m_pSalesBarExp:stopAllActions()
    self.ui.m_pSalesBarExp:runAction(scaleTo)
    self.ui.m_expTxt:setString(CC_CMDITOA(cur) .. "/" .. CC_CMDITOA(max))
end

function integrateMonthCardView:setOffsetView(params)
    local tblP = dictToLuaTable(params)
    local monthCardList = MonthCardController.getInstance():getGroupMonthCardList()
    for i,v in ipairs(monthCardList) do
        if v.data and v.data[1] and v.data[1].monthData and  v.data[1].monthData.mItemId == tblP.id and i > 3 then 
            if self.monthLevelSwitch then
                self.ui.m_listTable:setContentOffset(CCPoint(0, i*240 - self.ui.m_listTable:getContentSize().height))
            else
                self.ui.m_listTableNoExtra:setContentOffset(CCPoint(0, i*240 - self.ui.m_listTableNoExtra:getContentSize().height))
            end
            return
        end
    end
end

function integrateMonthCardView:onEnter()
    registerScriptObserver(self, self.initDataView, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.initDataView, MSG_PAY_FAILED)
    registerScriptObserver(self, self.initDataView, GOLDEXCHANGE_SHOW_COMMAND)
    registerScriptObserver(self, self.updateExtra, "integrateMonthCardView:updateExtra")
    registerScriptObserver(self, self.setOffsetView, "integrateMonthCardView:setOffsetView")
end

function integrateMonthCardView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, MSG_PAY_FAILED)
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)
    unregisterScriptObserver(self, "integrateMonthCardView:updateExtra")
    unregisterScriptObserver(self, "integrateMonthCardView:setOffsetView")
	MonthCardController.getInstance():setOffset(nil)
end

function integrateMonthCardView:tableCellTouched(tab, cell)
    if cell then
        cell:showRewardInfo()
    end
end

function integrateMonthCardView:pushUpdateTipCountMsg( )
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateMonthCard"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function integrateMonthCardView:initDataView()
    if self.new_weeklycard then
        -- 新版开关
        local monthCardList = MonthCardController.getInstance():getGroupMonthCardList()
        self.monthCardList = monthCardList
        -- dump(self.monthCardList, "new version self.monthCardList is: ",10)
    else
        local monthCardList = MonthCardController.getInstance():getMonthCardList()
        local monthExchangeList = LiBaoController.getInstance():getExchangeItemByType("5")
        self.monthCardList = {}
        for key, monthInfo in pairs(monthExchangeList) do
            if monthCardList[monthInfo.id] then
                self.monthCardList[#self.monthCardList + 1] = monthInfo
            else
                -- monthcard
                -- dump("monthcard LiBao id["..monthInfo.id.."] is not exit ")
            end
        end
        -- dump(self.monthCardList, "self.monthCardList is: ", 10)
        table.sort(self.monthCardList, function(A, B)
                -- 月卡排序，可领奖的在前，可购买在中间，已领奖的在最后，同级别的看order
                local orderA = monthCardList[A.id]:canReward() and (monthCardList[A.id].mAccepted and 0 or 200) or 100
                local orderB = monthCardList[B.id]:canReward() and (monthCardList[B.id].mAccepted and 0 or 200) or 100

                if orderA == orderB then
                    return A.m_sortorder > B.m_sortorder
                else
                    return orderA > orderB
                end
            end)
    end
    -- dump(self.monthCardList, "set integrateMonthCardView table data", 10)
    if self.monthLevelSwitch then
        self.ui:setTableViewDataSource("m_listTable", self.monthCardList)

        -- 跳转到科技二队列
        local offset = MonthCardController.getInstance():getOffset()
        local viewSize = self.ui.m_listNode:getContentSize()
        local contentHeight = self.ui.m_listTable:getContentSize().height

        if offset and offset > viewSize.height then
            self.ui.m_listTable:setContentOffset(CCPoint(0, offset - contentHeight), true)
        end
    else
        self.ui:setTableViewDataSource("m_listTableNoExtra", self.monthCardList)
        -- 跳转到科技二队列
        if nil ~= MonthCardController.getInstance():getOffset() and MonthCardController.getInstance():getOffset() > (240 * 3) then
            self.ui.m_listTableNoExtra:setContentOffset(CCPoint(0, 960 - self.ui.m_listTableNoExtra:getContentSize().height), true)
        end
    end

   
    self:pushUpdateTipCountMsg()
end

function integrateMonthCardView:onPowerBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local power = MonthCardController.getInstance():getMonthPower()
    local view = Drequire("game.WelfareIntegrate.monthCard.MonthCardAllPropertyView"):create(1, atoi(power.level))
    PopupViewController:addPopupView(view)
end

function integrateMonthCardView:onExpBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local exp = MonthCardController.getInstance():getMonthExp()
    local view = Drequire("game.WelfareIntegrate.monthCard.MonthCardPropertyView"):create(2, atoi(exp.level))
    PopupViewController:addPopupView(view)
end

function integrateMonthCardView:onShopBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.shop.AllStoreView"):create()
	if view then 
		view:setCurrentPage("28")
		PopupViewController:addPopupInView(view)
	end
end

function integrateMonthCardView:onTipBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local text = getLang("350124", getLang("350121"))
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(text)
	PopupViewController:addPopupView(view)
end

return integrateMonthCardView