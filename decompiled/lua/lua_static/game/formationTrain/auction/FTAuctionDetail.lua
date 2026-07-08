-- @Author: yanwei
-- @Date:   2020-06-30 15:00:46
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-06 16:56:34
-- 拍卖行阵法的详情
local Utils = Drequire('game.formationTrain.utils.Utils')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTDetailView = Drequire('game.formationTrain.main.FTDetailView')
local FTAuctionDetail = class('FTAuctionDetail', FTDetailView, FTIconBase)
function FTAuctionDetail:create( ftObj, params )
	local view = FTAuctionDetail.new()
	Drequire("game.formationTrain.auction.FTAuctionDetail_ui"):create(view, 1)
	if view:initView(ftObj, params) then
		return view
	end
end

function FTAuctionDetail:setAuctionView( info, showAuctBtn )
	-- info拍卖信息，showAuctBtn是否展示竞拍按钮
	self.ui.m_nodeBtn:setVisible(not showAuctBtn)
	self.ui.m_nodeBtnAuction:setVisible(showAuctBtn)
	self.control:setAuctionItem(self.ui.m_sprItem1)
	self.control:setAuctionItem(self.ui.m_sprItem2)
	if showAuctBtn then
		self.ui.m_lblJP:setString(getLang('6000005'))--6000005 	竞拍
		self.ui.m_lblYKJ:setString(getLang('6000006'))--6000006 	一口价
		local state = info.userState
		state = tonumber(state)
		local buyPrice = info.buyPrice or 0
		self.ui.m_nodeBuy:setVisible(true)
		self.ui.m_nodeAuction:setVisible(true)
		if tonumber(buyPrice)>0 then
			--两个
			self.ui.m_nodeBuy:setVisible(true)
			self.ui.m_nodeBuy:setPositionX(146)
			self.ui.m_nodeAuction:setPositionX(-146)
			self.ui.m_lblBuyNum:setString(buyPrice)
		else
			--一个
			self.ui.m_nodeBuy:setVisible(false)
			self.ui.m_nodeAuction:setPositionX(0)
		end
		if state == 1 then
			--已竞购
			self.ui.m_lblJP:setString(getLang('6000064'))--6000064 	已出价
			self.ui.m_btnAuction:setEnabled(false)
		else
			self.ui.m_btnAuction:setEnabled(true)
		end
		local price = tonumber(info.auctionPrice)
		if price == 0 then
			price = tonumber(info.initPrice)
		end
		self.ui.m_lblAuctionNum:setString(price)
	end
	--时间
	local endTime = tonumber(info.endTime)/1000
	local nowTime = getTimeStamp()
	local timeDesc = Utils.formatAuctLeftTime(endTime-nowTime)
	self.ui.m_lblTime:setString(timeDesc)

	self.auctionInfo = info
end

function FTAuctionDetail:onClickAuction(  )
	--竞拍
	self:call("closeSelf")
	
	local view = Drequire('game.formationTrain.auction.FTAuctionAuct'):create(self.auctionInfo)
	PopupViewController:addPopupView(view)

end

function FTAuctionDetail:onClickBuy(  )
	--买
	self:call("closeSelf")
	
	local view = Drequire('game.formationTrain.auction.FTAuctionBuy'):create(self.auctionInfo)
	PopupViewController:addPopupView(view)
end

return FTAuctionDetail