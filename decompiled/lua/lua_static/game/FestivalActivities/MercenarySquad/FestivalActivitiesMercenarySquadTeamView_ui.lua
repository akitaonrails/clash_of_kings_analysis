----------------------------
-- Author: Elex
-- Date: 2020-06-04 Thursday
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
local FestivalActivitiesMercenarySquadTeamView_ui = class("FestivalActivitiesMercenarySquadTeamView_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadTeamView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadTeamView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadTeamView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesMercenarySquadTeamView_ui:initLang()
	LabelSmoker:setText(self.m_labelInfo, "140247")
	ButtonSmoker:setText(self.m_btnDismissTeam, "42804520")
end

function FestivalActivitiesMercenarySquadTeamView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadTeamView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesMercenarySquadTeamView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActivitiesMercenarySquadTeamView_ui:onClickDismissTeam(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDismissTeam", pSender, event)
end

function FestivalActivitiesMercenarySquadTeamView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function FestivalActivitiesMercenarySquadTeamView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamCell", 1, 20, "FestivalActivitiesMercenarySquadTeamCell")
end

function FestivalActivitiesMercenarySquadTeamView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesMercenarySquadTeamView_ui

