-- @Author: yanwei
-- @Date:   2020-08-07 11:13:33
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-10-20 17:45:52
-- 拍卖行商店
local ListSuperClass = Drequire("game.tournament.RacingExchangeStoreNode")
local AuctShopList = class('AuctShopList', ListSuperClass)

local ControllerSuperClass = require("game.shop.ShopMallController")
local AuctShopController = class("ControllerSuperClass",ControllerSuperClass)

local FTAuctionShop = class('FTAuctionShop', cc.Node)

function FTAuctionShop:create( contenSize )
	local view = FTAuctionShop.new()
	Drequire('game.formationTrain.auction.FTAuctionShop_ui'):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTAuctionShop:initView(  )
	self.shopController = AuctShopController.new('117')
	self:setAdImage()

	--tabelView
	local listSize = self.ui.m_content:getContentSize()
	local shopNode = AuctShopList:create(listSize, self.shopController)
    self.ui.m_content:addChild(shopNode,-1)
    self.m_shopNode = shopNode

    self.isFirst = true
    return true
end

function FTAuctionShop:refreshView(  )
	--打点

	if not self.isFirst then
		self.shopController:getSellItem()
	end

	self.isFirst = false
end

function FTAuctionShop:setAdImage(  )
    local sf = utils.getSafeSpriteFrame("ftAuct_shopBg.png","blankFrame.png")
    self.ui.m_adPic1:setSpriteFrame(sf)
end

function FTAuctionShop:startCutdown(  )
	self:stopCutDown()
	 self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutdown(dt) end, 1, false)
end

function FTAuctionShop:stopCutDown(  )
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	end
end

function FTAuctionShop:updateCutdown( ... )
	self.endTime = 0
	local endTime = self.endTime/1000
	local nowTime = getTimeStamp()
	local leftTime = endTime - nowTime
	if leftTime>=0 then
		self.ui.m_leftTime2:setString(getLang('9442059', format_time(leftTime)))--9442059=商品刷新时间：{0}
	else
		--刷新
	end
end

function FTAuctionShop:onAddClick(  )
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.shopController:getCurrenceId()))
end

function FTAuctionShop:setCurrencyIcon()
	local currId = self.shopController:getCurrenceIcon()
	utils.resetItemIcon(self.ui.m_juanSpr,currId)
	 CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_juanSpr, 30, true)
end

function FTAuctionShop:onGetItem(  )
	self:setCurrencyIcon()
	self:updateNum()
end

function FTAuctionShop:updateNum(  )
	local t_count = self.shopController:getCurrenceCount()
	self.ui.m_juantxt:setString('x' .. CC_CMDITOA(t_count))
	local posX = self.ui.m_juantxt:getPositionX()+self.ui.m_juantxt:getContentSize().width
	posX = math.max(posX, 368)
	self.ui.m_addBtn:setPositionX(posX)
end

function FTAuctionShop:onEnter(  )
	registerScriptObserver(self, self.onGetItem, self.shopController.m_getShopItemnotifyKey)
	registerScriptObserver(self, self.updateNum, MSG_TOOL_CHANGE)
end

function FTAuctionShop:onExit(  )
	unregisterScriptObserver(self, self.shopController.m_getShopItemnotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	self:stopCutDown()
end

---------AuctShopList---------------
function AuctShopList:create(viewSize, controller)
	AuctShopList.ShopController = controller
    local node = AuctShopList.new(viewSize)
    if node:initNode() then return node end
end

function AuctShopList:getShopCtrl(  )
	--控制类
	return AuctShopList.ShopController
end

function AuctShopList:gridAtIndex(tabView, idx)
	if idx >= #self.itemData then return end

	local cell = tabView:dequeueGrid()

	if not cell then
        cell = Drequire('game.formationTrain.auction.FTAuctionShopCell'):create(self:getShopCtrl())
	end
	cell:refreshCell(self.itemData[idx + 1], idx)

	return cell
end

------------AuctShopController--------------

function AuctShopController:getCurrenceId()
    if self.m_currenceId then
        return self.m_currenceId
    end

    local infoData = self:getLastInfoRespData()
    self.m_currenceId = infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36005440"
    return self.m_currenceId
end

function AuctShopController:getCurrenceIcon()
    if self.m_currenceIcon then
        return self.m_currenceIcon
    end

    local itemId = self:getCurrenceId()
    self.m_currenceIcon = CCCommonUtilsForLua:call("getIcon", tostring(itemId)) or "ftAuct_goods.png"
    return self.m_currenceIcon 
end

function AuctShopController:getCurrenceCount()
    local itemId = self:getCurrenceId()
    local _, info = utils.getItemNameByItemId(itemId)
    return info and info:call("getCNT") or 0
end

function AuctShopController:getLocalData()
    local t = self.m_itemInBasin
    if not t then
        local ori_t = CCCommonUtilsForLua:getGroupByKey("discount_mall")
        t = {}
        for _,v in pairs(ori_t) do
            t[v.item_id] = v
        end
        self.m_itemInBasin = t
    end

    return t
end

return FTAuctionShop

