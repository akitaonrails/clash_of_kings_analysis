-- 这个类当做基类吧，好多类继承了，尽量少改动吧，要改就继承重写
local RacingExchangeStoreCell = class("RacingExchangeStoreCell", Drequire("game.shop.ShopMallCell"))

local currencyIcon = "militaryRank_honor.png"
local TournamentControllerInst = TournamentControllerInst
local ONE_DAY_SECONDS = 24 * 60 * 60

function RacingExchangeStoreCell:create(ctr)
    TournamentControllerInst = ctr
    return RacingExchangeStoreCell.new("game.tournament.RacingExchangeStoreCell_ui", "RacingExchangeStore_BuyConfirm")
end

function RacingExchangeStoreCell:setController(ctr)
    TournamentControllerInst = ctr
end

function RacingExchangeStoreCell:onEnter()
    if self:isRacingExchangeStoreNodeCell() then
        self:startUnlockTimeSchedule()
    end
end

function RacingExchangeStoreCell:onExit()
    if self:isRacingExchangeStoreNodeCell() then
        self:stopUnlockTimeSchedule()
    end
end

function RacingExchangeStoreCell:showOther()
    local levelLimit = self.m_info:getItemSellLevel()
    local curGrade = TournamentControllerInst:getCurrentRaceData("curGrade")
    local phaseId = atoi(TournamentControllerInst:getPhaseId(curGrade))

    if levelLimit > phaseId then
        local ladder_process = TournamentControllerInst:getTableConfigName('ladder_process')
        local levelName = CCCommonUtilsForLua:call("getPropByIdGroup", ladder_process, tostring(levelLimit), "name")
        self.ui.m_desLabel:setString(getLang("171050", getLang(levelName)))
        self.ui.m_desLabel:setColor(cc.c3b(255, 35, 35))
        self.ui.m_desLabel:setVisible(true)
    else
        self.ui.m_desLabel:setVisible(false)
    end

    self.ui.m_itemNode1:removeAllChildren()
    local icon = CCLoadSprite:createSprite(currencyIcon)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 38, true)
    self.m_currencyIcon = icon
    self.ui.m_itemNode1:addChild(icon)

    self.ui.m_itemNumLabel:setScale(0.9)
    self.ui.m_itemNumLabel:setPositionX(-15)

    if self:isRacingExchangeStoreNodeCell() then
        self:refreshRacingStoreLayout()
        self:refreshUnlockState()
    end
end

function RacingExchangeStoreCell:checkBuyCondition()
    local curGrade = TournamentControllerInst:getCurrentRaceData("curGrade")
    local phaseId = atoi(TournamentControllerInst:getPhaseId(curGrade))
    local levelLimit = self.m_info:getItemSellLevel()
    local price = tonumber(self.m_info:getItemSellPrice())
    local count = atoi(TournamentControllerInst:getCurrentRaceData("curCoin"))
    if self:isRacingExchangeStoreNodeCell() and self:isUnlockTimeFeatureOpen() then
        return phaseId >= levelLimit and count >= price and not self:isUnlockTimeLocked()
    else
        return phaseId >= levelLimit and count >= price
    end
end

function RacingExchangeStoreCell:playClickEffect()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function RacingExchangeStoreCell:onBuyButtonClick()
    self:playClickEffect()
    if self:isUnlockTimeLocked() then
        return
    end

    local shopData = self.m_info

    local price = tonumber(shopData:getItemSellPrice())
    local count = self.getNowHave and self.getNowHave() or atoi(TournamentControllerInst:getCurrentRaceData("curCoin"))
    local maxBuyMoney = math.max(1, math.floor(count / price))

    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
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
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or currencyIcon
    params.id = shopData:getShopTargetId()

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
end

function RacingExchangeStoreCell:getUnlockTime()
    if not self:isUnlockTimeFeatureOpen() then
        return 0
    end

    local info = self.m_info and self.m_info.m_info
    return tonumber(info and info.unlockTime) or 0
end

function RacingExchangeStoreCell:isUnlockTimeFeatureOpen()
    local owner = self.m_storeNodeOwner
    return owner and owner.isRacingExchangeUnlockOpen and owner:isRacingExchangeUnlockOpen()
end

function RacingExchangeStoreCell:isRacingExchangeStoreNodeCell()
    local owner = self.m_storeNodeOwner
    return owner and owner.isFromRacingExchange and owner:isFromRacingExchange()
end

function RacingExchangeStoreCell:recordRacingStoreOriginPosition(node, key)
    if not node or self[key] then
        return
    end

    self[key] = node:getPositionY()
end

function RacingExchangeStoreCell:refreshRacingStoreLayout()
    if not self:isRacingExchangeStoreNodeCell() then
        return
    end

    self:recordRacingStoreOriginPosition(self.ui.m_nameLabel, "m_originNameLabelY")

    if self.ui.m_nameLabel and self.m_originNameLabelY then
        self.ui.m_nameLabel:setPositionY(self.m_originNameLabelY + 23)
    end

    if self.ui.m_desLabel then
        self.ui.m_desLabel:setPositionY(self.ui.m_nameLabel:getPositionY() - 30)
    end

    if self.ui.m_lblTime then
        self.ui.m_lblTime:setPositionY(self.ui.m_desLabel:getPositionY() - 30)
    end
end

function RacingExchangeStoreCell:getUnlockLeftTime()
    local unlockTime = self:getUnlockTime()
    if unlockTime <= 0 then
        return 0
    end

    return math.max(0, math.ceil(unlockTime / 1000 - getTimeStamp()))
end

function RacingExchangeStoreCell:isUnlockTimeLocked()
    return self:getUnlockLeftTime() > 0
end

function RacingExchangeStoreCell:getUnlockTimeText(leftTime)
    leftTime = math.max(0, tonumber(leftTime) or 0)
    if leftTime > ONE_DAY_SECONDS then
        return getLang("52792248", tostring(math.ceil(leftTime / ONE_DAY_SECONDS)))
    end

    local hour = math.floor(leftTime / 3600)
    local minute = math.floor(leftTime % 3600 / 60)
    local second = math.floor(leftTime % 60)
    return getLang("52792249", string.format("%02d:%02d:%02d", hour, minute, second))
end

function RacingExchangeStoreCell:refreshUnlockState()
    local leftTime = self:getUnlockLeftTime()
    local isLocked = leftTime > 0

    if self.ui.m_nodeLock then
        self.ui.m_nodeLock:setVisible(isLocked)
    end

    if self.ui.m_lblTime then
        self.ui.m_lblTime:setVisible(isLocked)
        if isLocked then
            self.ui.m_lblTime:setString(self:getUnlockTimeText(leftTime))
        end
    end

    self:updateBuyButtonState()
end

function RacingExchangeStoreCell:updateBuyButtonState()
    if not self.ui.m_buyButton or not self.m_info then
        return
    end

    local canBuyNum = self.m_info:getAllCanBuyNum()
    local hasBuyNum = self.m_info:getHasBuyNum()
    if canBuyNum > 0 and hasBuyNum >= canBuyNum then
        self.ui.m_buyButton:setEnabled(false)
    else
        self.ui.m_buyButton:setEnabled(self:checkBuyCondition())
    end
end

function RacingExchangeStoreCell:startUnlockTimeSchedule()
    if self.m_unlockScheduleId then
        return
    end

    self.m_unlockScheduleId = self:getScheduler():scheduleScriptFunc(function()
        self:refreshUnlockState()
    end, 1, false)
end

function RacingExchangeStoreCell:stopUnlockTimeSchedule()
    if not self.m_unlockScheduleId then
        return
    end

    self:getScheduler():unscheduleScriptEntry(self.m_unlockScheduleId)
    self.m_unlockScheduleId = nil
end

return RacingExchangeStoreCell