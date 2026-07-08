-- @Author: yanwei
-- @Date:   2020-06-23 10:19:04
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-26 11:53:22
-- 竞购界面每一个Item
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local AuctionType = FormationTrainCtr.AuctionType
local Utils = Drequire('game.formationTrain.utils.Utils')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTAuctionAllItem = class('FTAuctionAllItem', cc.Node)

function FTAuctionAllItem:create(  )
	local item = FTAuctionAllItem.new()
	CCBLoadFile('FTAuctionAllItem', item)
	item:initView()
	return item
end

function FTAuctionAllItem:initView( ... )
	self.control = FormationTrainCtr:getInstance()
	self.configModel = self.control:getConfigModel()
	self.m_lblYKJ:setString(getLang('6000006'))--6000006 	一口价
	self.m_itemPriceDes1:setString(getLang('6000103'))--6000103 	一口价单价:
	self.m_itemPriceDes2:setString(getLang('6000104'))--6000104 	竞拍单价:

	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_btn:setSwallowsTouches(false)
    self.control:setAuctionItem(self.m_sprItem1)
    self.control:setAuctionItem(self.m_sprItem2)
end

function FTAuctionAllItem:refreshItem( info, idx )
	-- body
	self.info = info
	self.idx = idx
	self:setItem()
	local endTime = tonumber(self.info.endTime)/1000
	local nowTime = getTimeStamp()
	local timeDesc = Utils.formatAuctLeftTime(endTime-nowTime)
	-- Dprint((endTime-nowTime)/3600, idx)
	self.m_lblTime:setString(timeDesc)
	self:updateCollect()
	self:updateButtons()
end

function FTAuctionAllItem:setItem(  )
	-- 设置道具
	local handleID = tonumber(self.info.handleID) or AuctionType.AuctionFTObj
	if handleID == AuctionType.AuctionFTObj then
		self.m_ftNode:setVisible(true)
		self.m_itemNode:setVisible(false)
		FTIconBase:setNormalPros({
			icon = self.m_icon, 
			bg = self.m_kuang_bg, 
			name_pos = self.m_name, 
			pros = self.m_prosNode,
		}, self.info.ftObj)
		FTIconBase:setBestEffectNum(self.m_lblPros, self.info.ftObj)
	elseif handleID == AuctionType.AuctionItem then
		self.m_ftNode:setVisible(false)
		self.m_itemNode:setVisible(true)
		local itemObj = self.info.itemObj
		if not itemObj then
			return
		end
		local itemNum = tonumber(itemObj.num)
		CCCommonUtilsForLua:createGoodsIcon(itemObj.itemId, self.m_picNode1, cc.size(94, 94))
		local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(itemObj.itemId))
		self.m_itemName:setString(toolInfo:call('getName'))
		self.m_numLabel1:setString(CC_CMDITOA(itemNum))
		local buyPrice = tonumber(self.info.buyPrice) or 0
		local auctionPrice = tonumber(self.info.auctionPrice)
		if auctionPrice == 0 then
			auctionPrice = tonumber(self.info.initPrice)
		end
		self.m_itemPrice1:setString(string.format("%.2f", buyPrice/itemNum))
		self.m_itemPrice2:setString(string.format("%.2f", auctionPrice/itemNum))
	end
end

function FTAuctionAllItem:setIdx( idx )
	-- body
end

function FTAuctionAllItem:updateCollect(  )
	--刷新收藏
	local isCollect = tonumber(self.info.collect)
	local path = table.concat({'ftAuct_collect'..isCollect+1, '.png'})
	self.m_btnCollect:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", path), CCControlStateNormal);
    self.m_btnCollect:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", path), CCControlStateHighlighted);
end

function FTAuctionAllItem:updateButtons(  )
	-- 刷新两个按钮
	local buyPrice = self.info.buyPrice or 0
	local state = tonumber(self.info.userState)
	if tonumber(buyPrice)>0 then
		--两个
		self.m_nodeBuy:setVisible(true)
		self.m_nodeBuy:setPositionX(224)
		self.m_nodeAuction:setPositionX(82)
		self.m_lblBuyNum:setString(buyPrice)
	else
		--一个
		self.m_nodeBuy:setVisible(false)
		self.m_nodeAuction:setPositionX(155)
	end
	if state == 1 then
		--已竞购
		self.m_btnAuction:setEnabled(false)
		self.m_lblJP:setString(getLang('6000064'))--6000064 	已出价
	else
		self.m_btnAuction:setEnabled(true)
		self.m_lblJP:setString(getLang('6000005'))--6000005 	竞拍
	end
	local price = tonumber(self.info.auctionPrice)
	if price == 0 then
		price = tonumber(self.info.initPrice)
	end
	self.m_lblAuctionNum:setString(price)
end

function FTAuctionAllItem:onClickSelf(  )
	-- 我的详情
	local handleID = tonumber(self.info.handleID) or AuctionType.AuctionFTObj
	if handleID == AuctionType.AuctionFTObj then
		local FTAuctionDetail = Drequire('game.formationTrain.auction.FTAuctionDetail')
		local view = FTAuctionDetail:create(self.info.ftObj, {title = getLang('9711885')})
		view:setAuctionView(self.info, true)
		PopupViewController:addPopupView(view)
	elseif handleID == AuctionType.AuctionItem then
		--6000105 	商品详情
		local FTAuctionItemDetail = Drequire('game.formationTrain.auction.FTAuctionItemDetail')
		local view = FTAuctionItemDetail:create(self.info, {title = getLang('6000105')})
		view:setAuctionView()
		PopupViewController:addPopupView(view)
	end
end

function FTAuctionAllItem:onClickCollect( ... )
	-- 收藏
	local state = tonumber(self.info.userState)
	if state == 1 then
		LuaController:flyHint("", "", getLang('6000065'))--6000065 	已出价商品无法取消收藏
		return
	end
	local state = tonumber(self.info.collect)
	local cmdManager = self.control:getAuctionCmd()
	cmdManager:reqCollectCmd(self.info.uuid, (state+1)%2)
end

function FTAuctionAllItem:onClickRecord(  )
	-- 出价记录
	local view = Drequire('game.formationTrain.auction.FTAuctionPriceRecord'):create(self.info)
	PopupViewController:addPopupView(view)
end

function FTAuctionAllItem:onClickAuction( ... )
	-- 竞拍
	local view = Drequire('game.formationTrain.auction.FTAuctionAuct'):create(self.info)
	PopupViewController:addPopupView(view)
end

function FTAuctionAllItem:onClickBuy( ... )
	-- 一口价
	local view = Drequire('game.formationTrain.auction.FTAuctionBuy'):create(self.info)
	PopupViewController:addPopupView(view)
end

function FTAuctionAllItem:onCollect( tbl )
	-- 收藏的消息
	if not self:isVisible(true) then
		return
	end
	local uuid = tbl.uuid
	if self.info.uuid == uuid then
		self:updateCollect()
	end
end

function FTAuctionAllItem:onAuction( tbl )
	-- 竞购
	if not self:isVisible(true) then
		return
	end
	if self.info.uuid == tbl.uuid then
		self:updateCollect()
		self:updateButtons()
	end
end

function FTAuctionAllItem:onRefresh( tbl )
	-- 刷新商品
	if not self:isVisible(true) then
		return
	end
	local info = tbl.info
	if self.info.uuid == info.uuid then
		self:refreshItem(info, self.idx)
	end
end

function FTAuctionAllItem:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionCollect, self.onCollect, self)
	gNotifierCenter:listen(Events.FTAuctionAuction, self.onAuction, self)
	gNotifierCenter:listen(Events.FTAuctionRefreshItem, self.onRefresh, self)
end

function FTAuctionAllItem:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionCollect, self.onCollect, self)
	gNotifierCenter:ignore(Events.FTAuctionAuction, self.onAuction, self)
	gNotifierCenter:ignore(Events.FTAuctionRefreshItem, self.onRefresh, self)
end

return FTAuctionAllItem