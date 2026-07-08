-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-27 18:51:00
local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Shop")
local VipDukeShop = class("VipDukeShop",superClass)

local cellClassSupper = superClass.CellClass
local cellClass = class("VipDukeShopCell",cellClassSupper)

function cellClass:create(mgrIns)
    cellClass.s_mgrIns = mgrIns
    return cellClass.new("game.tournament.RacingExchangeStoreCell_ui", "RacingExchangeStore_BuyConfirm")
end

function cellClass:showOther(  )
    cellClassSupper.showOther(self)
    local info = self.m_info.m_info

    self.ui.m_desLabel:setVisible( true )
    local dukeIns = self.m_dukeIns
    if not dukeIns then
        dukeIns = require("game.Vip.VipDukeMgr").getInstance()
        self.m_dukeIns = dukeIns
    end

    local itemId = info.itemId
    local lvl2Group = self:getShopCtrl():getLocalDataByItemId(itemId)
    if not table.isNilOrEmpty( lvl2Group ) then
        local s_arr = string.split( lvl2Group.nobility_level, '|' )
        self.ui.m_desLabel:setString( getLang( s_arr[2],getLang( s_arr[1] ) ) )
    end

    local need_lvl = info.nobilityLevel
    assert(need_lvl)
    local enable_flag = tonumber(need_lvl) <= tonumber(dukeIns:getCurDukeLevel( ))
    self.ui.m_buyButton:setEnabled( enable_flag )

    if not self.m_had_createIcon then
        self.m_had_createIcon = true
        local tl = self.ui.m_desLabel
        local pa = tl:getParent(  )
        local sf = utils.getSafeSprite( 'duke_03.png', 'blankFrame.png' )
        pa:addChild(sf)
        local px,py = tl:getPosition(  )

        local ts = 0.4

        local off_x = sf:getContentSize(  ).width * ts
        sf:setScale( ts )
        sf:setPosition( cc.p(px + off_x/2 - 5,py - 10) )
        tl:setPositionX( px + off_x )

        self.ui.m_hotTxt:setScale( 1.4 )
    end
end

function cellClass:onBuyButtonClick()
    local shopData = self.m_info

    local price = tonumber(shopData:getItemSellPrice())
    local count = self.getNowHave and self:getNowHave() or 0
    local maxBuyMoney = math.max(1, math.floor(count / price))
    local realCanBuy = math.max(0, math.floor(count / price))

    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId = shopData:getBuyItemId()
    local maxNum = tonumber(shopData.m_info.allBuyTimes) - shopData.m_info.alreadyBuyTimes

    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
    params.messagePosted = self.messagePosted
    -- params.priceType = comumeItemID
    params.singlePoint = price
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or 'blankFrame.png'
    params.id = shopData:getShopTargetId()
    params.hasNum = count

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)

end

function VipDukeShop:getShopMgrIns(  )
    return require("game.Vip.VipDukeShopMgr").getInstance()
end

function VipDukeShop:setAdImage(  )
    self.m_top:setVisible( false )
end

function VipDukeShop:adjustSize( data )
    local ex_h = 50
    return cc.size(data.width,data.height + ex_h)
end

function VipDukeShop:getCellClass(  )
    return cellClass
end

return VipDukeShop

