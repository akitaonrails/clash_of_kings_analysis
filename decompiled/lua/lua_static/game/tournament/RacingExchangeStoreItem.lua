-- @Author: yanwei
-- @Date: 2022-10-13 15:32:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-10-13 15:32:08
-- 竞技场商店用到的cell
local cellSuper = Drequire("game.tournament.RacingExchangeStoreCell")
local RacingExchangeStoreItem = class('RacingExchangeStoreItem', cellSuper)

local currencyIcon = "militaryRank_honor.png"
local TournamentControllerInst = TournamentControllerInst
function RacingExchangeStoreItem:create(ctr)
    TournamentControllerInst = ctr
    local view = RacingExchangeStoreItem.new("game.tournament.RacingExchangeStoreCell_ui", "RacingExchangeStore_BuyConfirm")
    view:setController(ctr)
    return view
end

function RacingExchangeStoreItem:showOther()
    cellSuper.showOther(self)
    -- 竞技场修改支持数量
    local shopData = self.m_info
    if not string.isNilOrEmpty(shopData.m_info.minNum) then
        self.ui.m_numNode:setPositionY(-30)
        local itemNumTxt = table.concat({'x',atoi(shopData.m_info.minNum)})
        self.ui.m_itemNum:setString(itemNumTxt)
    end
end

function RacingExchangeStoreItem:onBuyButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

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
    params.hasNum = atoi(TournamentControllerInst:getCurrentRaceData("curCoin"))
    params.singlePoint = price
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or currencyIcon
    params.id = shopData:getShopTargetId()

    if not string.isNilOrEmpty(shopData.m_info.minNum) then
        params.iconNum = atoi(shopData.m_info.minNum)
    end

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
end

return RacingExchangeStoreItem