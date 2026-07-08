-- @Author: yanwei
-- @Date:   2020-06-23 11:33:16
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-09 10:41:22
-- 我的竞拍Item
local FTAuctionAllItem = Drequire('game.formationTrain.auction.FTAuctionAllItem')
local FTAuctionOwnCollectItem = class('FTAuctionOwnCollectItem', FTAuctionAllItem)

function FTAuctionOwnCollectItem:create(  )
	local item = FTAuctionOwnCollectItem.new()
	CCBLoadFile('FTAuctionOwnCollectItem', item)
	item:initView()
	return item
end

function FTAuctionOwnCollectItem:initView(  )
	FTAuctionAllItem.initView(self)
end

function FTAuctionOwnCollectItem:refreshItem( info, idx )
	-- body
	FTAuctionAllItem.refreshItem(self, info, idx)

	self:updateTips()
end

function FTAuctionOwnCollectItem:updateTips(  )
	-- 刷新tip
	local state = tonumber(self.info.userState)
	self.m_nodeTip:setVisible(true)
	if state == 0 then
		self.m_lblTip:setString(getLang('6000053'))--6000053 	未出价
	elseif state == 1 then
		self.m_nodeTip:setVisible(false)
	elseif state == 2 then
		self.m_lblTip:setString(getLang('6000052'))--6000052 	竞价被超过
	end
end

function FTAuctionOwnCollectItem:setIdx( idx )
	-- body
end

function FTAuctionOwnCollectItem:onAuction( tbl )
	--override
	-- 竞购
	FTAuctionAllItem.onAuction(self, tbl)
	if not self:isVisible(true) then
		return
	end
	if self.info.uuid == tbl.uuid then
		self:updateTips()
	end
end

return FTAuctionOwnCollectItem