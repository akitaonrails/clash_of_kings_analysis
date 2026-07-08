local AutoQueueItemView = class("AutoQueueItemView", PopupBaseView)

function AutoQueueItemView:create()
    local view = AutoQueueItemView.new()
    Drequire("game.autoQueue.AutoQueueItemView_ui"):create(view, 1)
    if view:initView() then return view end
end

function AutoQueueItemView:ctor()
    self.ctrl = require("game.autoQueue.AutoQueueController").getInstance()
    self.saveItems = {}

    local staminaUse = self.ctrl:getTotalUseStamina()
    local staminaLimit = self.ctrl:getStaminaLimit()
    self.staminaRest = atoi(staminaLimit) - atoi(staminaUse)
end

function AutoQueueItemView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    local staminaItems = self.ctrl:getStaminaItems()

    local function correctCb(itemId, num)
        self:correct(itemId, num)
    end

    for _, itemId in ipairs(staminaItems) do
        local tInfo = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
        local maxNum = tInfo and tInfo:call("getCNT") or 0
        local chooseNum = 0
        table.insert(self.saveItems, 
            {
                ["itemId"] = itemId,
                ["saveNum"] = saveNum,
                ["maxNum"] = maxNum,
                ["chooseNum"] = chooseNum,
                ["correctCb"] = correctCb,
            })
    end
    self.ui:setTableViewDataSource("m_listTabView", self.saveItems)
    self.ui.m_listTabView:setTouchEnabled(false)
    self:updateStaminaDesc()
    
    registerTouchHandler(self)
    return true
end

function AutoQueueItemView:updateStaminaDesc()
    local staminaCount = 0
    for _, data in ipairs(self.saveItems) do
        local staminaPer = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "goods", data.itemId, "para"))
        staminaCount = staminaCount + (staminaPer * data.chooseNum)
    end

    local descStr = getLang("681285", CC_CMDITOA(staminaCount), CC_CMDITOA(self.staminaRest))
    self.ui.m_descLabel:setString(descStr)
end

function AutoQueueItemView:correct(itemId, num)
    local staminaCount = 0
    local staminaPerTemp = 0
    local otherStaminaCount = 0
    for _, data in ipairs(self.saveItems) do
        local staminaPer = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "goods", data.itemId, "para"))
        
        if data.itemId == itemId then
            data.chooseNum = num
            staminaPerTemp = staminaPer
            staminaCount = staminaCount + (staminaPer * data.chooseNum)
        else
            otherStaminaCount = otherStaminaCount + (staminaPer * data.chooseNum)
        end
    end

    local correctNum = 0
    local overflow = staminaCount + otherStaminaCount - self.staminaRest
    if overflow > 0 and staminaPerTemp > 0 then
        local subNum  = math.ceil(overflow / staminaPerTemp)
        correctNum = num - subNum

        for _, data in ipairs(self.saveItems) do
            if data.itemId == itemId then
                data.chooseNum = correctNum
                break
            end
        end
        local notifier = CCDictionary:create()
        notifier:setObject(CCString:create(itemId), "itemId")
        notifier:setObject(CCString:create(tostring(correctNum)), "correctNum")
        CCSafeNotificationCenter:postNotification("AUTO_QUEUE_CORRECT", notifier)
    end

    self:updateStaminaDesc()
end

function AutoQueueItemView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function AutoQueueItemView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

function AutoQueueItemView:onClickSave()
    local saveItems = ""
    
    for _, data in ipairs(self.saveItems) do
        if data.chooseNum > 0 then
            saveItems = saveItems .. data.itemId .. ";" .. data.chooseNum .. "|"
        end
    end

    local len = string.len(saveItems)
    saveItems = string.sub(saveItems, 1, len - 1)

    local data = {}
    data.saveItems = saveItems
    self.ctrl:saveData(data)

    PopupViewController:call("removePopupView", self)
end

return AutoQueueItemView