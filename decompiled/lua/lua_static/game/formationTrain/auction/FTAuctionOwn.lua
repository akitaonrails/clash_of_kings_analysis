-- @Author: yanwei
-- @Date:   2020-06-22 18:19:45
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-07 15:46:09
-- 我的贸易
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionOwn = class('FTAuctionOwn', cc.Node)

function FTAuctionOwn:create( contenSize )
	-- body
	local view = FTAuctionOwn.new();
	Drequire('game.formationTrain.auction.FTAuctionOwn_ui'):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTAuctionOwn:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.auctionModel = self.control:getAuctionModel()
	self._tabIdx = 1 --点击哪一个tab
	self._nodeSell = nil
	self._nodeCollect = nil
	self.ui.redPoint_ownSell:setVisible(false)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang('6000062'))--6000062 	我的出售
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang('6000063'))--6000063 	我的竞标
	return true
end

function FTAuctionOwn:refreshView( ... )
	-- 刷新界面
	self:refreshTab(self._tabIdx)
end

function FTAuctionOwn:refreshTab( idx )
	-- 刷新tab
	self._tabIdx = idx;
	for i = 1, 2 do
		self.ui['m_btnTab'..i]:setEnabled(i ~= idx)
	end
	if self._nodeSell then
		self._nodeSell:setVisible(false)
	end
	if self._nodeCollect then
		self._nodeCollect:setVisible(false);
	end
	local contentSize = self.ui.m_nodeContent:getContentSize()
	if idx == 1 then
		self.control:setAuctionTab('TabSell')
		if not self._nodeSell then
			self._nodeSell = Drequire('game.formationTrain.auction.FTAuctionOwnSell'):create(contentSize)
			self.ui.m_nodeContent:addChild(self._nodeSell)
		end
		self._nodeSell:setVisible(true)
		self._nodeSell:refreshView()
	else
		self.control:setAuctionTab('TabCollect')
		if not self._nodeCollect then
			self._nodeCollect = Drequire('game.formationTrain.auction.FTAuctionOwnCollect'):create(contentSize)
			self.ui.m_nodeContent:addChild(self._nodeCollect)
		end
		self._nodeCollect:setVisible(true)
		self._nodeCollect:refreshView()
	end
end
function FTAuctionOwn:onTabClick1( ... )
	-- 切换
	self:refreshTab(1)

end
function FTAuctionOwn:onTabClick2( ... )
	-- 切换
	self:refreshTab(2)
end

function FTAuctionOwn:onRedPoint(  )
	local have = self.auctionModel:checkOpIndex()
	self.ui.redPoint_ownSell:setVisible(have)
end

function FTAuctionOwn:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionOwnSellRedPoint, self.onRedPoint, self)
end

function FTAuctionOwn:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionOwnSellRedPoint, self.onRedPoint, self)
end

return FTAuctionOwn