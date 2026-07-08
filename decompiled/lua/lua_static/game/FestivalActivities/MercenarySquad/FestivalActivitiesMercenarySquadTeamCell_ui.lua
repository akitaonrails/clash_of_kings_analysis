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
local FestivalActivitiesMercenarySquadTeamCell_ui = class("FestivalActivitiesMercenarySquadTeamCell_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadTeamCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadTeamCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadTeamCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesMercenarySquadTeamCell_ui:initLang()
	LabelSmoker:setText(self.m_lblBuff, "42804510")
	LabelSmoker:setText(self.m_lblNoMember, "42804512")
	ButtonSmoker:setText(self.m_btnJoin, "42804523")
	ButtonSmoker:setText(self.m_btnRemove, "42804519")
	ButtonSmoker:setText(self.m_btnInvite, "115265")
end

function FestivalActivitiesMercenarySquadTeamCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadTeamCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesMercenarySquadTeamCell_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

function FestivalActivitiesMercenarySquadTeamCell_ui:onClickRemove(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRemove", pSender, event)
end

function FestivalActivitiesMercenarySquadTeamCell_ui:onClickInvite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvite", pSender, event)
end

function FestivalActivitiesMercenarySquadTeamCell_ui:onClickRole(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRole", pSender, event)
end

return FestivalActivitiesMercenarySquadTeamCell_ui

