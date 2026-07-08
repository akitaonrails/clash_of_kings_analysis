----------------------------
-- Author: Elex
-- Date: 2017-06-22 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local ActivityRankListView_ui = class("ActivityRankListView_ui")

--#ui propertys


--#function
function ActivityRankListView_ui:create(owner, viewType)
	local ret = ActivityRankListView_ui.new()
	CustomUtility:LoadUi("ActivityRankListView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function ActivityRankListView_ui:initLang()
end

function ActivityRankListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityRankListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityRankListView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function ActivityRankListView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function ActivityRankListView_ui:onTabButtonClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButtonClick1", pSender, event)
end

function ActivityRankListView_ui:onTabButtonClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButtonClick2", pSender, event)
end

function ActivityRankListView_ui:onTabButtonClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButtonClick3", pSender, event)
end

function ActivityRankListView_ui:onTabButtonClick4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButtonClick4", pSender, event)
end

function ActivityRankListView_ui:onRankingButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankingButtonClick", pSender, event)
end

function ActivityRankListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rankTable", "game.rank.ActivityRankListRankCell", 1, 10, "ActivityRankListRankCell")
	TableViewSmoker:createView(self, "m_rewardTable", "game.rank.ActivityRankListRewardCell", 1, 20, "ActivityRankListRewardCell")
end

function ActivityRankListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityRankListView_ui

