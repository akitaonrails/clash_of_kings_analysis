local GreenServerBp2026BuyLevelView = class("GreenServerBp2026BuyLevelView",
    function()
        return PopupBaseView:call("create")
    end
)

GreenServerBp2026BuyLevelView.__index = GreenServerBp2026BuyLevelView

local GreenServerBp2026Controller = require("game.GreenServerNewBp.GreenServerBp2026Controller").getInstance()

ActivityBlessingRewardStatus = ActivityBlessingRewardStatus or {
    REWARD_STATUS_YES = 0,
    REWARD_STATUS_NO = 1,
    REWARD_STATUS_FINISHED = 2
}

function GreenServerBp2026BuyLevelView:create(params)
    local view = GreenServerBp2026BuyLevelView.new()
    Drequire("game.GreenServerNewBp.GreenServerBp2026BuyLevelView_ui"):create(view, 1)
    if view:initView(params or {}) == false then
        return nil
    end
    return view
end

function GreenServerBp2026BuyLevelView:initView(params)
    self.m_minNum = 1
    self.m_curNum = self.m_minNum
    self.m_maxNum = math.max((params.maxLevel or 0) - (params.curLevel or 0), 0)
    self.m_maxLevel = params.maxLevel or 0
    self.m_minLevel = params.curLevel or 0
    self.unlockBP1 = params.unlockBP1
    self.m_arrLevelInfo = params.levelInfo or {}
    self.m_moneyIcon = params.moneyIcon or "ui_gold.png"
    self.m_requestedRewardIds = {}

    if self.m_maxNum <= 0 then
        self.m_curNum = 0
        self.ui.m_btnBuy:setEnabled(false)
    end

    self:initUI()

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true
end

function GreenServerBp2026BuyLevelView:initUI()
    self.ui.m_lblTitle:setString(getLang("52689935"))
    self:initSlider()
    self:initEditBox()

    if not string.isNilOrEmpty(self.m_moneyIcon) then
        local moneySpr = CCLoadSprite:createSprite(self.m_moneyIcon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
        if moneySpr then
            local costParent = self.ui.m_lblCost and self.ui.m_lblCost:getParent()
            if costParent then
                costParent:addChild(moneySpr)
                moneySpr:setPosition(self.ui.m_lblCost:getPositionX() - 35, self.ui.m_lblCost:getPositionY())
            end
            CCCommonUtilsForLua:call("setSpriteMaxSize", moneySpr, 45, true)
        end
    end
end

function GreenServerBp2026BuyLevelView:initSlider()
    local thunmImg = CCLoadSprite:createSprite("huadongtiao1.png")
    local progImg = CCLoadSprite:createSprite("huadongtiao2.png")
    local bgImg = CCLoadSprite:createSprite("huadongtiao3.png")
    bgImg:setContentSize(self.ui.m_nodeBar:getContentSize())
    bgImg:setVisible(false)
    self.m_controlSlider = cc.ControlSlider:create(bgImg, progImg, thunmImg)
    self.m_controlSlider:setAnchorPoint(CCPoint(0.5, 0.5))
    self.m_controlSlider:setPosition(CCPoint(self.ui.m_nodeBar:getContentSize().width / 2, self.ui.m_nodeBar:getContentSize().height / 2))
    self.m_controlSlider:setEnabled(self.m_maxNum > 0)
    self.m_controlSlider:setMinimumValue(self.m_minNum)
    self.m_controlSlider:setMaximumValue(math.max(self.m_maxNum, self.m_minNum))

    local function valueChanged(pSender)
        if not pSender or self.m_maxNum <= 0 then
            return
        end
        local changedInt = math.max(math.min(math.floor(pSender:getValue()), self.m_maxNum), self.m_minNum)
        if changedInt == self.m_curNum then
            return
        end
        self.m_syncingEditBox = true
        self.m_editBox:setText(tostring(changedInt))
        self.m_syncingEditBox = false
        self.m_curNum = changedInt
        self:updateRewardInfo(self.m_curNum + self.m_minLevel)
    end
    self.m_controlSlider:addHandleOfControlEvent(valueChanged, 256)
    self.ui.m_nodeBar:addChild(self.m_controlSlider)
end

function GreenServerBp2026BuyLevelView:initEditBox()
    local img = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")
    img:setAnchorPoint(0.5, 0.5)
    self.m_editBox = CCEditBox:create(self.ui.m_nodeEdit:getContentSize(), img)
    self.m_editBox:setPosition(self.ui.m_nodeEdit:getContentSize().width / 2, self.ui.m_nodeEdit:getContentSize().height / 2)
    self.m_editBox:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_editBox:setFontSize(22)
    self.m_editBox:setFontColor(cc.c3b(255, 255, 255))
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_editBox:setPlaceHolder(tostring(self.m_curNum))
    if self.m_maxNum <= 0 then
        self.m_editBox:setPlaceHolder("0")
    end

    self:updateRewardInfo(self.m_minLevel + self.m_curNum)

    self.m_editLastTime = "0"
    local function editCB(strEventName, pSender)
        if self.m_syncingEditBox then
            return
        end
        if tostring(pSender) == "return" or tostring(pSender) == "changed" then
            local editText = self.m_editBox:getText()
            if string.len(editText) == 0 then
                local num = self.m_maxNum > 0 and self.m_minNum or 0
                self.m_editLastTime = tostring(num)
                self.m_controlSlider:setValue(num)
                if num == self.m_curNum then
                    self:updateRewardInfo(self.m_minLevel + self.m_curNum)
                end
                return
            end
            if tonumber(editText) == nil then
                self.m_editBox:setText(self.m_editLastTime)
            end
            self.m_editLastTime = self.m_editBox:getText()
            if tonumber(self.m_editBox:getText()) ~= nil then
                local num = tonumber(self.m_editBox:getText())
                num = math.max(math.min(num, self.m_maxNum), self.m_minNum)
                local numStr = tostring(num)
                if numStr ~= self.m_editBox:getText() then
                    self.m_syncingEditBox = true
                    self.m_editBox:setText(numStr)
                    self.m_syncingEditBox = false
                    self.m_editLastTime = numStr
                end
                if num ~= self.m_curNum then
                    self.m_curNum = num
                    self.m_controlSlider:setValue(num)
                    self:updateRewardInfo(self.m_minLevel + self.m_curNum)
                else
                    self.m_controlSlider:setValue(num)
                end
            end
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB)
    self.ui.m_nodeEdit:addChild(self.m_editBox)
end

function GreenServerBp2026BuyLevelView:onTouchBegan(x, y)
    if x < 1 and y < 1 then
        return false
    end
    self.onTouch = false
    if touchInside(self.ui.m_touchNode, x, y) then
        self.onTouch = true
    end
    return true
end

function GreenServerBp2026BuyLevelView:onTouchMoved(x, y)
end

function GreenServerBp2026BuyLevelView:onTouchEnded(x, y)
    if not self.onTouch and touchInside(self.ui.m_touchNode, x, y) == false then
        self.m_editBox:unregisterScriptEditBoxHandler()
        self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")
    end
end

function GreenServerBp2026BuyLevelView:onBtnBuyClick()
    self.m_editBox:unregisterScriptEditBoxHandler()
    CCSafeNotificationCenter:postNotification("MsgGreenServerBp2026BuyLevel", CCInteger:create(self.m_curNum))
    self = tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")
end

function GreenServerBp2026BuyLevelView:onBtnSubClick()
    local sliderValue = self.m_controlSlider:getValue() - 1
    sliderValue = math.max(self.m_minNum, sliderValue)
    self.m_controlSlider:setValue(sliderValue)
    if sliderValue == self.m_curNum then
        self:updateRewardInfo(self.m_minLevel + self.m_curNum)
    end
end

function GreenServerBp2026BuyLevelView:onBtnAddClick()
    local sliderValue = self.m_controlSlider:getValue() + 1
    sliderValue = math.min(self.m_maxNum, sliderValue)
    self.m_controlSlider:setValue(sliderValue)
    if sliderValue == self.m_curNum then
        self:updateRewardInfo(self.m_minLevel + self.m_curNum)
    end
end

function GreenServerBp2026BuyLevelView:updateRewardInfo(tagLevel)
    local params = self:getRewardArr(tagLevel)
    local allRewards = {}
    local needReqRewardIds = {}
    for i = 1, #params.arrRwd do
        local rewardId = params.arrRwd[i]
        local rwd = GlobalData:call("getCachedRewardData", rewardId)
        local rwdData = arrayToLuaTable(rwd) or {}
        if #rwdData == 0 and rewardId and tostring(rewardId) ~= "" and not self.m_requestedRewardIds[tostring(rewardId)] then
            self.m_requestedRewardIds[tostring(rewardId)] = true
            table.insert(needReqRewardIds, rewardId)
        end
        for j = 1, #rwdData do
            rwdData[j]["group"] = 2
            rwdData[j]["unlock"] = true
            rwdData[j]["receives"] = GreenServerLoginBp2026RewardStatus.REWARD_STATUS_NO

            local isFind = false
            for k = 1, #allRewards do
                if allRewards[k].value and rwdData[j].value and allRewards[k].value.id == rwdData[j].value.id then
                    isFind = true
                    allRewards[k].value.num = tostring((tonumber(allRewards[k].value.num) or 0) + (tonumber(rwdData[j].value.num) or 0))
                    break
                end
            end

            if not isFind then
                rwdData[j]["view"] = self.ui.m_nodeList
                table.insert(allRewards, rwdData[j])
            end
        end
    end
    if #needReqRewardIds > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", needReqRewardIds)
    end

    self.ui:setTableViewDataSource("m_tableView", allRewards)
    self.ui.m_lblCost:setString(tostring(params.needGold))
    self.ui.m_lblDesc:setString(getLang("52689936", tostring(tagLevel)))
    if params.needGold <= GlobalDataCtr.getPlayerGold() and self.m_curNum > 0 then
        self.ui.m_lblCost:setColor(cc.c3b(255, 255, 0))
        self.ui.m_btnBuy:setEnabled(true)
    else
        self.ui.m_lblCost:setColor(cc.c3b(255, 0, 0))
        self.ui.m_btnBuy:setEnabled(false)
    end
end

function GreenServerBp2026BuyLevelView:getRewardArr(tagLevel)
    local params = {arrRwd = {}, needGold = 0}
    for i = self.m_minLevel + 1, tagLevel do
        local info = self.m_arrLevelInfo[i]
        if info then
            params.needGold = params.needGold + GreenServerBp2026Controller:getBuyLevelGold(info, i)
            if info.freeReward and tostring(info.freeReward) ~= "" then
                table.insert(params.arrRwd, info.freeReward)
            end
            if self.unlockBP1 then
                if info.payReward and tostring(info.payReward) ~= "" then
                    table.insert(params.arrRwd, info.payReward)
                end
            end
        end
    end
    return params
end

return GreenServerBp2026BuyLevelView
