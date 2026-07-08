-- @Author: yanwei
-- @Date:   2020-06-23 19:18:31
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-26 14:42:26
-- 一口价购买
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local AuctionType = FormationTrainCtr.AuctionType
local FTAuctionBuy = class('FTAuctionBuy', PopupBaseView)

function FTAuctionBuy:create( data )
	local view = FTAuctionBuy.new()
	Drequire("game.formationTrain.auction.FTAuctionBuy_ui"):create(view, 1)
	if view:initView(data) then
		return view
	end
end

function FTAuctionBuy:initView( data )
	self:registerTouchFuncs()
	self.control = FormationTrainCtr:getInstance()
	self._ftInfo = data

	self.ui.m_titleLabel:setString(getLang('6000022'))--6000022 	购买道具
	self.ui.m_lblNowDesc:setString(getLang('6000019'))--6000019 	当前竞价：
	self.ui.m_pLabelBuyTips:setString(getLang('6000023'))--6000023 	您确定一口价购买此物品吗？
	self.ui.m_pLabelTTFBuy:setString(getLang('6000024'))--6000024 	一口价：
	self.control:setAuctionItem(self.ui.m_sprItem1)
	self.control:setAuctionItem(self.ui.m_sprItem2)

	local auctPrice = tonumber(data.auctionPrice)
	if auctPrice == 0 then
		auctPrice = tonumber(data.initPrice)
	end
	self.ui.m_lblNowPrice:setString(auctPrice)
	local buyPrice = data.buyPrice
	self.ui.m_lblBuy:setString(buyPrice)
	
	self:setItem()
	return true
end

function FTAuctionBuy:setItem(  )
	local handleID = tonumber(self._ftInfo.handleID) or AuctionType.AuctionFTObj
	if handleID == AuctionType.AuctionFTObj then
		self.ui.m_ftNode:setVisible(true)
		self.ui.m_itemNode:setVisible(false)
		FTIconBase:setNormalPros({
			icon = self.ui.m_icon, 
			bg = self.ui.m_kuang_bg, 
			name_pos = self.ui.m_name, 
		}, self._ftInfo.ftObj)
		FTIconBase:setBestEffectNum(self.ui.m_lblPros, self._ftInfo.ftObj)
	elseif handleID == AuctionType.AuctionItem then
		self.ui.m_ftNode:setVisible(false)
		self.ui.m_itemNode:setVisible(true)
		local itemObj = self._ftInfo.itemObj
		if not itemObj then
			return
		end
		local itemNum = tonumber(itemObj.num)
		CCCommonUtilsForLua:createGoodsIcon(itemObj.itemId, self.ui.m_picNode1, cc.size(94, 94))
		local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(itemObj.itemId))
		self.ui.m_itemName:setString(toolInfo:call('getName'))
		self.ui.m_numLabel1:setString(CC_CMDITOA(itemNum))
	end
end

function FTAuctionBuy:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function FTAuctionBuy:onTouchMoved( ... )
	-- body
end

function FTAuctionBuy:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_touchNode, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function FTAuctionBuy:onClickClose( ... )
	self:call("closeSelf")
end

function FTAuctionBuy:onClickBuy(  )
	-- 购买
	local buyPrice = tonumber(self._ftInfo.buyPrice)
	if not self.control:checkAuctionItemEnough(buyPrice) then
		return
	end
	--6000096={0}白金币将被扣除，是否确定一口价购买？
	YesNoDialog:call("showYesDialog", getLang("6000096", buyPrice), false, cc.CallFunc:create(function ( ... )
		local cmd = self.control:getAuctionCmd()
		local auctPrice = tonumber(self._ftInfo.auctionPrice or 0)
		cmd:reqBuyCmd(self._ftInfo.uuid, buyPrice, tonumber(auctPrice))
		self:onClickClose()
	end), false)
end

return FTAuctionBuy