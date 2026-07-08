-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-09 21:21:54
local superClass = Drequire("game.tournament.RacingExchangeStoreNode")
local SingleFestival2019ShopImpl = class("SingleFestival2019ShopImpl", superClass)

-- RacingExchangeStoreCell
local cellSuper = Drequire("game.tournament.RacingExchangeStoreCell")
local cellClass = class("SingleFestival2019Cell",cellSuper)

function cellClass:create()
    return cellClass.new("game.tournament.RacingExchangeStoreCell_ui", "RacingExchangeStore_BuyConfirm")
end

function cellClass:showOther()
	cellSuper.showOther(self)

	local shopData = self.m_info
	local itemId = shopData.m_info.itemId
	local mgrIns = self:getShopCtrl()
	local ld_data = mgrIns:getLocalData()

	self.ui.m_hotnode2:setVisible(true)
	local perNum = ld_data and ld_data[itemId] and ld_data[itemId].percent ~= '0' and (ld_data[itemId].percent .. "%") or getLang("101224")
	self.ui.m_hotTxt:setString(perNum)

	utils.resetItemIcon(self.m_currencyIcon,self:getShopCtrl():getCurrenceId())
	
	local shopData = self.m_info

	local max = tonumber(shopData.m_info.allBuyTimes or '1')
	local cur = math.min(tonumber(shopData.m_info.alreadyBuyTimes),max)
	local lt = max - cur

	self.ui.m_numNode:setVisible(true)
    self.ui.m_lLabel:setString(tostring(cur))
    self.ui.m_rLabel:setString(tostring(max))
    self.ui.m_lineLabel:setString('/')

    self.ui.m_buyButton:setEnabled(lt > 0)

    self.ui.m_nameLabel:setVisible(false)
    self.ui.m_nameLabel2:setString(self.ui.m_nameLabel:getString())
end

function cellClass:getCurrencyIcon(  )
	local itemId = self:getShopCtrl():getCurrenceId()
	local icon = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
	return icon
end

function cellClass:checkBuyCondition()
    local price = tonumber(self.m_info:getItemSellPrice())
    local count = self:getNowHave()
    return count >= price
end

function cellClass:getShopCtrl(  )
	local tIns = self.m_curIns
	if not tIns then
		tIns = require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance():getShopMgrIns()
		self.m_curIns = tIns
	end
	return tIns
end

function cellClass:getNowHave(  )
	local mIns = require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance():getShopMgrIns()
	local itemId = mIns:getCurrenceId()
	local _,info = utils.getItemNameByItemId(itemId)
	return info and info:call("getCNT") or 0
end

function cellClass:onBuyButtonClick()
    local shopData = self.m_info

    local price = tonumber(shopData:getItemSellPrice())
    local count = self.getNowHave and self.getNowHave()
    local maxBuyMoney = math.max(1, math.floor(count / price))
    local realCanBuy = math.max(0, math.floor(count / price))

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
    -- params.priceType = comumeItemID
    params.singlePoint = price
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or currencyIcon
    params.id = shopData:getShopTargetId()
    params.hasNum = count

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)

end

function SingleFestival2019ShopImpl:create(viewSize)
	--utils.dump(viewSize,"SingleFestival2019ShopImpl:create")
    local node = SingleFestival2019ShopImpl.new(viewSize)
    if node:initNode() then
    	return node 
    end
end

function SingleFestival2019ShopImpl:getShopCtrl(  )
	local tIns = self.m_curIns
	if not tIns then
		tIns = require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance():getShopMgrIns()
		self.m_curIns = tIns
	end
	return tIns
end

function SingleFestival2019ShopImpl:gridAtIndex(tabView, idx)
	if idx >= #self.itemData then return end

	local cell = tabView:dequeueGrid()

	if cell then
        cell:refreshCell(self.itemData[idx + 1], idx)
	else
        cell = cellClass:create()
        -- cell = cellSuper:create()
        cell:refreshCell(self.itemData[idx + 1], idx)
	end

	return cell
end

local SingleFestival2019Shop = class("SingleFestival2019Shop",cc.Layer)

function SingleFestival2019Shop:ctor(data)
	utils.dump(data,"SingleFestival2019ShopImpl:create")

	local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/SingleFestival2019Shop.ccbi"
    local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
    if ccbNode == nil then
        dump("SingleFestival2019Shop loadccb error")
        return false
    end
    self:addChild(ccbNode)

    registerTouchHandler(self)

    local shopNode = SingleFestival2019ShopImpl:create(data)
    self.m_content:addChild(shopNode,-1)
    self.m_shopNode = shopNode


    -- self.m_helpBtn:addHandleOfControlEvent(handler(self,self.onHelpClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    self.m_addBtn:addHandleOfControlEvent(handler(self,self.onAddClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    local pClass = Drequire("utils.arrangeHorrizenCenter")
	self.m_adaptCenterCp = pClass.create(self.m_numRoot,6,640,2)

    self:setCurrencyIcon()
    self:refreshCurrence()


    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.m_top:setPositionY(data.height + 393)
		local wp = cc.p(0,data.height)
		local np = self.m_content:convertToNodeSpace(wp)
		self.m_touchBtn:setPositionY(np.y)
	end

    registerScriptObserver(self, self.refreshCurrence, MSG_TOOL_CHANGE)
end

function SingleFestival2019Shop:setCurrencyIcon(  )
	local currId = self.m_shopNode:getShopCtrl():getCurrenceId()
	utils.resetItemIcon(self.m_juanSpr,currId)
end

function SingleFestival2019Shop:onHelpClick(  )
	cclog("onHelpClick,,,")
end

function SingleFestival2019Shop:onAddClick(  )
	self.m_shopNode:getShopCtrl():showItemGetMethodView()
end

function SingleFestival2019Shop:onCleanup(  )
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	
end

function SingleFestival2019Shop:refreshCurrence(  )
	local itemId = self.m_shopNode:getShopCtrl():getCurrenceId()
	local _,info = utils.getItemNameByItemId(itemId)
	self.m_juantxt:setString('x' .. CC_CMDITOA(info and info:call("getCNT") or 0))
	self.m_adaptCenterCp:refreshLayout()
end

return SingleFestival2019Shop

