local AutoQueueMainView = class("AutoQueueMainView", PopupBaseView)

local FromViewEnum =
{
    WeekCard = 1, --月卡页面
    KillMonster = 2, --天罗地网
}

function AutoQueueMainView:create(fromView)
    local view = AutoQueueMainView.new(fromView)
    Drequire("game.autoQueue.AutoQueueMainView_ui"):create(view, 1)
    if view:initView() then return view end
end

function AutoQueueMainView:ctor(fromView)
    self.ctrl = require("game.autoQueue.AutoQueueController").getInstance()
    self.lower = 1
    self.upper = 1
    self.maxLevel = WorldController:call("getInstance"):getProperty("currentMonsterLevel") + 1
    self.maxLevel = self.maxLevel < 30 and self.maxLevel or 30
    self.autoCount = 3
    self.format = ""
    self.saveItems = ""
    self.force = 0
    self.fromView = fromView
end

function AutoQueueMainView:initView()
    registerTouchHandler(self)

    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    local size = self.ui.m_qLabel:getContentSize()
    local x = self.ui.m_qLabel:getPositionX()
    local newX = size.width + x + 18
    newX = newX > 40 and 40 or newX
    self.ui.m_autoCountNode:setPositionX(newX)

    local function editCB(strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            if self:checkToast() then 
                self.lowerEditBox:setText(tostring(self.lower))
                return
            end
            self.lower = math.floor(atoi(self.lowerEditBox:getText()))
            if self.lower > self.maxLevel then self.lower = self.maxLevel end
            if self.lower > self.upper then 
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("681268"))
                self.lower = self.upper 
            end
            if self.lower < 1 then self.lower = 1 end
            self.lowerEditBox:setText(tostring(self.lower))
            self:saveData("lv")
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用   
        end
    end
    self.lowerEditBox = self:createEditBox(self.ui.m_lowerNode, "", editCB)

    local function editCB(strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            if self:checkToast() then
                self.upperEditBox:setText(tostring(self.upper)) 
                return 
            end
            self.upper = math.floor(atoi(self.upperEditBox:getText()))
            if self.upper > self.maxLevel then self.upper = self.maxLevel end
            if self.upper < self.lower then 
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("681269"))
                self.upper = self.lower
            end
            self.upperEditBox:setText(tostring(self.upper))
            self:saveData("lv")
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用   
        end
    end
    self.upperEditBox = self:createEditBox(self.ui.m_upperNode, "", editCB)

    local function editCB(strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            if self:checkToast() then 
                self.autoCountEditBox:setText(tostring(self.autoCount))
                return 
            end
            self.autoCount = math.floor(atoi(self.autoCountEditBox:getText()))
            if self.autoCount > 3 then self.autoCount = 3 end
            if self.autoCount < 1 then self.autoCount = 1 end
            self.autoCountEditBox:setText(tostring(self.autoCount))
            self:saveData("autoCount")
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用   
        end
    end
    self.autoCountEditBox = self:createEditBox(self.ui.m_autoCountNode, "", editCB)
    self.ctrl:reqData()

    if GlobalDataCtr.checkIsGreenServer() then
        self.ui.m_forceNode:setVisible(false)
    end

    return true
end

function AutoQueueMainView:refreshWeekCard()
    local leftDay = self.ctrl:getWeekCardLeftDay()
    if leftDay > 0 then
        self.ui.m_autoCardLabel:setString(getLang("681410"))
    else
        self.ui.m_autoCardLabel:setString(getLang("681411"))
    end
    -- self.ui.m_autoCardLabel:setString(getLang("681265", tostring(leftDay)))
    local size = self.ui.m_autoCardLabel:getContentSize()
    local newX = size.width / 2 + 28
    newX = newX > 260 and 260 or newX
    self.ui.m_getNode:setPositionX(newX)
end

function AutoQueueMainView:onEnter()
    self:refreshWeekCard()
    registerScriptObserver(self, self.updateView, "AUTO_QUEUE_CHANGE")
    registerScriptObserver(self, self.updateQueueState, "AUTO_QUEUE_STATE")
end

function AutoQueueMainView:onExit()
    unregisterScriptObserver(self, "AUTO_QUEUE_CHANGE")
    unregisterScriptObserver(self, "AUTO_QUEUE_STATE")
end

function AutoQueueMainView:updateView()
    if self.ctrl.lv then
        local solts = splitString(self.ctrl.lv, ";")
        self.lower = atoi(solts[1])
        self.upper = atoi(solts[2])
        self.lowerEditBox:setText(tostring(self.lower))
        self.upperEditBox:setText(tostring(self.upper))
    end

    if self.ctrl.autoCount then
        self.autoCount = self.ctrl.autoCount
        self.autoCountEditBox:setText(tostring(self.autoCount))
    end

    self:updateQueueState()

    if self.ctrl:isOpen() then
        self.ui.m_beginBtn:setVisible(false)
        self.ui.m_closeBtn:setVisible(true)
        self:showFormatBtn(false)
    else
        self.ui.m_beginBtn:setVisible(true)
        self.ui.m_closeBtn:setVisible(false)
        self:showFormatBtn(true)
    end

    local staminaUse = self.ctrl:getTotalUseStamina()
    local staminaLimit = self.ctrl:getStaminaLimit()
    local staminaStr = getLang("681275", CC_CMDITOA(staminaUse), CC_CMDITOA(atoi(staminaLimit)))
    self.ui.m_staminaLabel:setString(staminaStr)

    local size = self.ui.m_staminaLabel:getContentSize()
    self.ui.m_addNode:setPositionX(size.width / 2 + 28)

    local staminaItems = self.ctrl:getStaminaItems()
    self.ui:setTableViewDataSource("m_listView", staminaItems)
    
    self.force = self.ctrl.force
    self.ui.m_forceSp:setVisible(self.force == 1)
end

function AutoQueueMainView:showFormatBtn(show)
    self.ui.m_cNode1:setVisible(show)
    self.ui.m_cNode2:setVisible(show)
    self.ui.m_cNode3:setVisible(show)
end

function AutoQueueMainView:updateQueueState()
    self.format = self.ctrl.format
    local formats = splitString(self.ctrl.format, ";")
    while #formats < 3 do
        table.insert(formats, 0)
    end
    
    for index = 1, #formats, 1 do
        local format = atoi(formats[index])
        if format > 0 then
            local name = TroopsController:call("getFormatNameByIndex", format)
            if name == "" then name = getLang("4249051", tostring(format)) end
            self.ui["m_formatName" .. index]:setString(name)

            local state = self.ctrl:getStateText(index)
            self.ui["m_formatState" .. index]:setString(state)
        else
            self.ui["m_formatName" .. index]:setString(getLang("681272"))
            self.ui["m_formatState" .. index]:setString("")
        end
    end
end

function AutoQueueMainView:createEditBox(node, placeHolder, editCB)
    local size = node:getContentSize()
    local sprite9 = CCLoadSprite:call("createScale9Sprite", "blankFrame.png")
    local editBox = CCEditBox:create(size, sprite9)
    editBox:setAnchorPoint(ccp(0, 0))
    editBox:setFontSize(14)
    editBox:setPlaceHolder(placeHolder)
    editBox:setMaxLength(18)
    editBox:setFontColor(cc.c3b(255, 255, 255))
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    editBox:setPosition(ccp(0, 0))
    node:addChild(editBox)
    editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    return editBox
end

function AutoQueueMainView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function AutoQueueMainView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

function AutoQueueMainView:onClickDetail()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("681287"))
	PopupViewController:addPopupView(view)
end

function AutoQueueMainView:pushPop()
	self:retain()
    PopupViewController:call("removePopupView", self)
    PopupViewController:call("pushPop", self, true)
    self:release()
end

function AutoQueueMainView:onClickGet()
    if self.fromView == FromViewEnum.WeekCard then 
        PopupViewController:call("removePopupView", self)
        return
    end

    if self.fromView == FromViewEnum.KillMonster then
        PopupViewController:call("removePopupView", self)
    else
        self:pushPop()
    end

    if not GlobalDataCtr.checkIsGreenServer() then
        local param = {index = 2,subIndex = 2}
        require("game.kpiCenter.kpiCenterController").showMainView(param)
    else
        local params = {}
        params.firstViewKey = "integrateMonthCard"
        params.orientationCard = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "auto_kill_monster", "k2")
        local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
        PopupViewController:addPopupInView(view)
    end
end

function AutoQueueMainView:onClickSubLeft()
    if self:checkToast() then return end
    self.lower = self.lower - 1
    self.lower = self.lower < 1 and 1 or self.lower
    self.lowerEditBox:setText(tostring(self.lower))
    self:saveData("lv")
end

function AutoQueueMainView:onClickAddLeft()
    if self:checkToast() then return end
    self.lower = self.lower + 1
    self.lower = self.lower > self.maxLevel and self.maxLevel or self.lower
    if self.lower > self.upper then
        self.lower = self.upper
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681268"))
    end
    self.lowerEditBox:setText(tostring(self.lower))
    self:saveData("lv")
end

function AutoQueueMainView:onClickSubRight()
    if self:checkToast() then return end
    self.upper = self.upper - 1
    if self.upper < self.lower then
        self.upper = self.lower
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681269"))
    end
    self.upperEditBox:setText(tostring(self.upper))
    self:saveData("lv")
end

function AutoQueueMainView:onClickAddRight()
    if self:checkToast() then return end
    self.upper = self.upper + 1
    self.upper = self.upper > self.maxLevel and self.maxLevel or self.upper
    self.upperEditBox:setText(tostring(self.upper))
    self:saveData("lv")
end

function AutoQueueMainView:onClickFormat(index)
    if self:checkToast() then return end
    PopupViewController:call("removePopupView", self)
    local view = Drequire("game.autoQueue.AutoQueueFormatView"):create(index)
    PopupViewController:addPopupView(view) 
end

function AutoQueueMainView:onClickFormat1()
    self:onClickFormat(1)
end

function AutoQueueMainView:onClickFormat2()
    self:onClickFormat(2)
end

function AutoQueueMainView:onClickFormat3()
    self:onClickFormat(3)
end

function AutoQueueMainView:onClickAdd()
    if self:checkToast() then return end
    local view = Drequire("game.autoQueue.AutoQueueItemView"):create()
    PopupViewController:addPopupView(view)
end

function AutoQueueMainView:onClickForce()
    if self:checkToast() then return end
    self.force = (self.force == 1) and 0 or 1
    self:saveData("force") 
end

function AutoQueueMainView:saveData(key)
    local data = {}
    if key == "lv" then
        data.lv = self.lower .. ";" .. self.upper
    end

    if key == "autoCount" then
        data.autoCount = self.autoCount
    end

    if key == "format" then
        data.format = self.format
    end

    if key == "saveItem" then
        data.saveItems = self.saveItems
    end

    if key == "force" then
        data.force = self.force
    end

    self.ctrl:saveData(data)
end

function AutoQueueMainView:onClickBegin()
    if self.ctrl:getWeekCardLeftDay() < 1 then
        local function confirm() self:onClickGet() end
        YesNoDialog:show(getLang("681263"), confirm)
        return 
    end

    if self.format == "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681281"))
        return
    end

    self.ctrl:syncStatus(1)
end

function AutoQueueMainView:onClickClose()
    self.ctrl:syncStatus(0)
end

function AutoQueueMainView:checkToast()
    if self.ctrl:isOpen() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681315"))
        return true
    end

    return false
end

return AutoQueueMainView
