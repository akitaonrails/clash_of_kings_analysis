-- @Author: yanwei
-- @Date:   2020-07-10 17:11:04
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-12-28 18:03:47
-- 阵法拍卖行的邮件
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local Utils = require('game.formationTrain.utils.Utils')
local FTAuctionMails = class('FTAuctionMails', PopupBaseView)

function FTAuctionMails:create(  )
	local view = FTAuctionMails.new()
	Drequire("game.formationTrain.auction.FTAuctionMails_ui"):create(view, 3)
	if view:initView() then
		return view
	end
end

function FTAuctionMails:initView(  )
	--适配
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_bottomNode, NODEPOS_X.BOTTOM)
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_listContainer, NODEPOS_X.CENTER)

	self.control = FormationTrainCtr:getInstance()
	self.auctionModel = self.control:getAuctionModel()
	self.pageIndex = 0
	self.isLoading = false
	self.isPageEnd = false
	self._tableData = {}
	self:call('setTitleName',getLang("6000078"))--6000078 	阵法拍卖邮箱
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_pBtnQuickReceive, getLang("175207"))--175207=一键收取&阅读
	self:createTableView()

	return true
end

function FTAuctionMails:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_listContainer:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.ui.m_listContainer:addChild(self.m_tableView)
end

function FTAuctionMails:cellSizeForTable(tab, idx)
	return 640, 110
end

function FTAuctionMails:tableCellAtIndex(tab, idx)
	local dataIdx = idx + 1
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire('game.formationTrain.auction.FTAuctionMailCell'):create()
	end
	cell:refreshCell(self._tableData[dataIdx], idx)
	return cell
end

function FTAuctionMails:numberOfCellsInTableView(tab)
	return #self._tableData
end

function FTAuctionMails:scrollViewDidScroll( tab )
	-- 滑动
	local min = self.m_tableView:minContainerOffset()
	if min.y>0 then
		return
	end
	if self.isLoading then
		return
	end
	if self.isPageEnd then
		return
	end
	local off = self.m_tableView:getContentOffset()
	if off.y>0 then
		local cmd = self.control:getAuctionCmd()
		cmd:reqMails(self.pageIndex+1)
		self.isLoading = true
	end
end

function FTAuctionMails:onClickDelete()
	-- 一键删除
	--52082002=是否删除已领取物品的邮件！
	local dialog = YesNoDialog:call("showYesDialog", getLang("52082002"),false,cc.CallFunc:create(function() 
		local cmd = self.control:getAuctionCmd()
		cmd:reqMailAllDelete()
	end ), true)
end

function FTAuctionMails:onQuickReceive(  )
	-- 一键领奖
	local uuids = self.auctionModel:getAllMailRewardIDs()
	local cmd = self.control:getAuctionCmd()
	cmd:reqMailAllReward(uuids)
end

function FTAuctionMails:onMails( tbl )
	-- 收到邮件
	if not tbl.info or #tbl.info<=0 then
		self.isPageEnd = true
		self.isLoading = false
		return
	end

	self.pageIndex = tbl.pageIndex
	self._tableData = self.auctionModel:getMailsData().info
	self.ui.m_noMail:setVisible(#self._tableData<=0)
	Utils.reloadData(self.m_tableView)
	self.isLoading = false
end

function FTAuctionMails:onAllReward( tbl )
	-- 一键领奖
	self._tableData = self.auctionModel:getMailsData().info
	self.ui.m_noMail:setVisible(#self._tableData<=0)
	Utils.reloadData(self.m_tableView)
end

function FTAuctionMails:onMailDelete(tbl)
	-- 一键删除
	local isAll = (tbl.uuids == nil)
	if isAll then
		local status = tonumber(tbl.status)
		if status == 0 then
			--105599=没有邮件可以删除
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("105599"))
			return
		end
		self.pageIndex = 0
		self.isLoading = false
		self.isPageEnd = false
		if not tbl.info or #tbl.info<=0 then
			self.isPageEnd = true
		end
	end
	self._tableData = self.auctionModel:getMailsData().info
	self.ui.m_noMail:setVisible(#self._tableData<=0)
	Utils.reloadData(self.m_tableView)
end

function FTAuctionMails:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionMails, self.onMails, self)
	gNotifierCenter:listen(Events.FTAuctionMailAllReward, self.onAllReward, self)
	gNotifierCenter:listen(Events.FTAuctionMailAllDelete, self.onMailDelete, self)
	local cmd = self.control:getAuctionCmd()
	cmd:reqMails(self.pageIndex)
	self.isLoading = true
end

function FTAuctionMails:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionMails, self.onMails, self)
	gNotifierCenter:ignore(Events.FTAuctionMailAllReward, self.onAllReward, self)
	gNotifierCenter:ignore(Events.FTAuctionMailAllDelete, self.onMailDelete, self)
end

return FTAuctionMails