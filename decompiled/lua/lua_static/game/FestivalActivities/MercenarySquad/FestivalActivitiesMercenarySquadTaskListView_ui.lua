----------------------------
-- Author: Elex
-- Date: 2020-04-01 Wednesday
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
local FestivalActivitiesMercenarySquadTaskListView_ui = class("FestivalActivitiesMercenarySquadTaskListView_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadTaskListView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadTaskListView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadTaskListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesMercenarySquadTaskListView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "42804542")
end

function FestivalActivitiesMercenarySquadTaskListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadTaskListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesMercenarySquadTaskListView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActivitiesMercenarySquadTaskListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTaskListCell", 1, 20, "FestivalActivitiesMercenarySquadTaskListCell")
end

function FestivalActivitiesMercenarySquadTaskListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesMercenarySquadTaskListView_ui

