----------------------------
-- Author: Elex
-- Date: 2020-03-31 Tuesday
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
local FestivalActivitiesMercenarySquadNode_ui = class("FestivalActivitiesMercenarySquadNode_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesMercenarySquadNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnMemberManager, "42804513")
	ButtonSmoker:setText(self.m_btnInvite, "42804514")
	ButtonSmoker:setText(self.m_btnCreateTeam, "42804524")
	ButtonSmoker:setText(self.m_btnQuitTeam, "42804518")
	ButtonSmoker:setText(self.m_btnTaskList, "42804542")
	ButtonSmoker:setText(self.m_btnTeam, "42804507")
	ButtonSmoker:setText(self.m_btnTaskGift, "42804508")
	ButtonSmoker:setText(self.m_btnCircleTask, "42804509")
end

function FestivalActivitiesMercenarySquadNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesMercenarySquadNode_ui:onClickMemberManager(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMemberManager", pSender, event)
end

function FestivalActivitiesMercenarySquadNode_ui:onClickInvite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvite", pSender, event)
end

function FestivalActivitiesMercenarySquadNode_ui:onClickCreateTeam(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCreateTeam", pSender, event)
end

function FestivalActivitiesMercenarySquadNode_ui:onClickQuitTeam(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuitTeam", pSender, event)
end

function FestivalActivitiesMercenarySquadNode_ui:onClickTaskList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTaskList", pSender, event)
end

function FestivalActivitiesMercenarySquadNode_ui:onBtnTeamClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTeamClick", pSender, event)
end

function FestivalActivitiesMercenarySquadNode_ui:onBtnTaskGiftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTaskGiftClick", pSender, event)
end

function FestivalActivitiesMercenarySquadNode_ui:onBtnCircleTaskClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCircleTaskClick", pSender, event)
end

function FestivalActivitiesMercenarySquadNode_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return FestivalActivitiesMercenarySquadNode_ui

