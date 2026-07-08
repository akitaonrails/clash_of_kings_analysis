----------------------------
-- Author: Elex
-- Date: 2020-07-23 Thursday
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
local TeamListView_ui = class("TeamListView_ui")

--#ui propertys


--#function
function TeamListView_ui:create(owner, viewType, paramTable)
	local ret = TeamListView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftTeamListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TeamListView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "45000239")
	LabelSmoker:setText(self.m_text1, "45000305")
	LabelSmoker:setText(self.m_timeLabel, "m_timeLabel")
	LabelSmoker:setText(self.m_pLabelTTF65, "45000317")
	ButtonSmoker:setText(self.m_createBtn, "45000308")
	ButtonSmoker:setText(self.m_rankBtn, "45000316")
end

function TeamListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TeamListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TeamListView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function TeamListView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function TeamListView_ui:onControlButton77(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton77", pSender, event)
end

function TeamListView_ui:onClickCreate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCreate", pSender, event)
end

function TeamListView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function TeamListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.match.TeamListCell", 1, 6, "WorldCraftTeamListCell")
end

function TeamListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TeamListView_ui

