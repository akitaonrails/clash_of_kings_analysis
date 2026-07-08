-- @Author: yanwei
-- @Date:   2019-11-26 16:52:05
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-10 15:41:52
local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivRewardView = class('DarkCivRewardView', function (  )
	return PopupBaseView:create()
end)

function DarkCivRewardView:create(  )
	local view = DarkCivRewardView.new()
	Drequire("game.darkCivilization.DarkCivRewardView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function DarkCivRewardView:initView(  )
	self:registerTouchFuncs()
	self.control = DarkCivilizationCtr.getInstance()
	self.buildingId = self.control.cityMap.buildingId
	self.m_tab = 0
	self.ui.m_titleLabel:setString(getLang('114109'))
	return true
end

function DarkCivRewardView:cellSizeForTable(tab, idx)
	--动态决定cell宽度
	local width, height = 580, 200
	if idx == 0 then
		width, height = 580, 280
	end
	if CCCommonUtilsForLua:isFunOpenByKey("dark_civilization_rank") and self.m_tab == 2 then
		width, height = 580, 100
	end
	return width, height
end

function DarkCivRewardView:refreshTableView(  )
	local data = self.control.rewardData
	if CCCommonUtilsForLua:isFunOpenByKey("dark_civilization_rank") then
		self.ui.m_rewardsTableView:setVisible(false)
		self.ui.m_nodeTab:setVisible(true)
		self:setViewByTab(1)
	else
		self.ui:setTableViewDataSource("m_rewardsTableView", data)
	end
end

function DarkCivRewardView:refreshRankTableView(  )
	local data = self.control.rankData
	self.ui:setTableViewDataSource("m_rankTableView", data)
end

function DarkCivRewardView:setViewByTab(tab)
	if tab == self.m_tab then 
		return
	end
	self.m_tab = tab
	self.ui.m_rewardsTableViewNew:setVisible(self.m_tab == 1)
	self.ui.m_nodeRank:setVisible(self.m_tab == 2)
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)
	if self.m_tab == 1 then
		self.ui:setTableViewDataSource("m_rankTableView", {})
		self.ui:setTableViewDataSource("m_rewardsTableViewNew", self.control.rewardData)
	else
		self.control:reqKillRankInfo(self.control.cityIndex)
		self.ui:setTableViewDataSource("m_rewardsTableViewNew", {})
	end
end

function DarkCivRewardView:onBtnLeft()
	self:setViewByTab(1)
end

function DarkCivRewardView:onBtnRight()
	self:setViewByTab(2)
end

function DarkCivRewardView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function DarkCivRewardView:onTouchMoved(x, y)

end

function DarkCivRewardView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        PopupViewController:call("getInstance"):call("goBackPopupView")
    end
end

function DarkCivRewardView:onEnter()
	Dprint('DarkCivRewardView:onEnter')
	registerScriptObserver(self, self.refreshTableView, MSG_DARKCIV_GET_REWARD)
	registerScriptObserver(self, self.refreshRankTableView, MSG_DARKCIV_GET_RANK_INFO)
	self.control:reqReward(self.control.cityIndex)
	--test yanwei
	--[[
	local data = {
		distributeReward = '256404',
		demolishReward = '256405',
		occupyReward = '256406',
		dailyReward = '256404',
		canDistribute = true
	}
    self.control:parseReward(data)
    ]]
end

function DarkCivRewardView:onExit()
	unregisterScriptObserver(self, MSG_DARKCIV_GET_REWARD)
	unregisterScriptObserver(self, MSG_DARKCIV_GET_RANK_INFO)
end

return DarkCivRewardView
