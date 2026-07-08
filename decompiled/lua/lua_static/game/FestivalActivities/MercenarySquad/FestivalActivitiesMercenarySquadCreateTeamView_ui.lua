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
local FestivalActivitiesMercenarySquadCreateTeamView_ui = class("FestivalActivitiesMercenarySquadCreateTeamView_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadCreateTeamView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadCreateTeamView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadCreateTeamView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesMercenarySquadCreateTeamView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "42804524")
	LabelSmoker:setText(self.m_labelInfo, "164570")
	LabelSmoker:setText(self.m_labelInfoTips, "110030")
	ButtonSmoker:setText(self.m_btnCreate, "confirm")
end

function FestivalActivitiesMercenarySquadCreateTeamView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadCreateTeamView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesMercenarySquadCreateTeamView_ui:onClickCreate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCreate", pSender, event)
end

function FestivalActivitiesMercenarySquadCreateTeamView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return FestivalActivitiesMercenarySquadCreateTeamView_ui

