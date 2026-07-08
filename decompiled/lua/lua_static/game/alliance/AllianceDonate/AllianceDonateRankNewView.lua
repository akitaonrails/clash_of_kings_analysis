-- 联盟捐献排行榜
local AllianceDonateRankNewView = class("AllianceDonateRankNewView",
	function()
		return PopupBaseView:create()
	end
)
AllianceDonateRankNewView.__index = AllianceDonateRankNewView

function AllianceDonateRankNewView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "LordsTerritory_face")
	local view = AllianceDonateRankNewView.new()
	Drequire("game.alliance.AllianceDonate.AllianceDonateRankNewView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AllianceDonateRankNewView:initView()
	self.ctrl = require("game.alliance.AllianceDonate.AllianceDonateRankNewController").getInstance()
	self.m_mainTab = 0
	self.m_subTab = 0
	self:setMainViewByTab(1)
	return true
end

function AllianceDonateRankNewView:setMainViewByTab(mainTab)
	if mainTab == self.m_mainTab then
		return
	end
	self.ui.m_nodeTab1:setVisible(mainTab == 1)
	self.ui.m_nodeTab2:setVisible(mainTab == 2)
	self.ui.m_btnMainTab1:setEnabled(mainTab ~= 1)
	self.ui.m_btnMainTab2:setEnabled(mainTab ~= 2)
	if mainTab == 1 then
		self:sendCmdGetData()
	else
		self:setSubViewByTab(1)
	end
	self.m_mainTab = mainTab
end

function AllianceDonateRankNewView:sendCmdGetData()
	self.rkCtrl = Drequire("game.CommonPopup.commonRank.CommonRankController").new()
	local params = {
		type = "alliance_donate",
		group = "local",
		page = 0,
		pageSize = 500,
		selfId = utils.getSelfUid(),
	}
	self.rkCtrl:reqData(params)
end

function AllianceDonateRankNewView:setSubViewByTab(subTab)
	if subTab == self.m_subTab then
		return
	end
	self.ui.m_btnLeft:setEnabled(subTab ~= 1)
	self.ui.m_btnCenter:setEnabled(subTab ~= 2)
	self.ui.m_btnRight:setEnabled(subTab ~= 3)
	self.ctrl:requestMemberDonateData(subTab)
	self.m_subTab = subTab
end

function AllianceDonateRankNewView:onClickMainTab1()
	self:setMainViewByTab(1)
end

function AllianceDonateRankNewView:onClickMainTab2()
	self:setMainViewByTab(2)
end

function AllianceDonateRankNewView:onBtnLeft()
	self:setSubViewByTab(1)
end

function AllianceDonateRankNewView:onBtnCenter()
	self:setSubViewByTab(2)
end

function AllianceDonateRankNewView:onBtnRight()
	self:setSubViewByTab(3)
end

function AllianceDonateRankNewView:reloadMainInfo(params)
	local tbl = self.rkCtrl:getRankDataByGroup("local")
	-- dump(tbl, "AllianceDonateRankNewView:reloadMainInfo", 10)
	local sourceData = tbl.rank or {}
	for k, v in pairs(sourceData) do
		v.mainTab = self.m_mainTab
	end
	self.ui:setTableViewDataSource("m_tableView1", sourceData)
end

function AllianceDonateRankNewView:reloadSubInfo(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceDonateRankNewView:reloadSubInfo", 10)
	local sourceData = tbl.donateRank or {}
	for k, v in pairs(sourceData) do
		v.mainTab = self.m_mainTab
	end
	self.ui:setTableViewDataSource("m_tableView2", sourceData)

	if tbl.refreshTime then
		self.ui.m_sprRefresh:setVisible(true)
		self.m_subRefreshTime = tonumber(tbl.refreshTime) or 0
		self:update(1)
	else
		self.ui.m_sprRefresh:setVisible(false)
		self.ui.m_lblRefreshTime:setString("")
	end
end

function AllianceDonateRankNewView:update(t)
	if self.m_subRefreshTime then
		local now = WorldController:call("getInstance"):call("getTime")
		local timeLeft = math.max(0, self.m_subRefreshTime - now)
		if timeLeft > 0 then
			self.ui.m_lblRefreshTime:setString(getLang("115824", CC_SECTOA(timeLeft/1000)))
		else
			self.ui.m_lblRefreshTime:setString("")
		end
	end
end

function AllianceDonateRankNewView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.reloadMainInfo, "msg.CommonRankView.getLocalPlayerRank")
	registerScriptObserver(self, self.reloadSubInfo, "MsgAllianceMemberDonateCommand")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function AllianceDonateRankNewView:onExit()
	unregisterScriptObserver(self, "msg.CommonRankView.getLocalPlayerRank")
	unregisterScriptObserver(self, "MsgAllianceMemberDonateCommand")
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

function AllianceDonateRankNewView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return AllianceDonateRankNewView
