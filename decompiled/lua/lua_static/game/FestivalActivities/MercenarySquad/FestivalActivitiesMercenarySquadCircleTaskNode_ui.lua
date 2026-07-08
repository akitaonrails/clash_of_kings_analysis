----------------------------
-- Author: Elex
-- Date: 2020-06-05 Friday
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
local FestivalActivitiesMercenarySquadCircleTaskNode_ui = class("FestivalActivitiesMercenarySquadCircleTaskNode_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadCircleTaskNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadCircleTaskNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadCircleTaskNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:initLang()
	LabelSmoker:setText(self.m_lblCircleNum, "42804534")
	LabelSmoker:setText(self.m_lblCanCircleNum, "42804535")
	LabelSmoker:setText(self.m_lblRefresh, "42804540")
	LabelSmoker:setText(self.m_lblFinishCircle, "42804546")
	ButtonSmoker:setText(self.m_btnReward, "9711905")
	ButtonSmoker:setText(self.m_btnNotice, "42804539")
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:onClickRole(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRole", pSender, event)
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:onClickNotice(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNotice", pSender, event)
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listHeadTableView", "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadPlayerCell", 0, 5, "FestivalActivitiesMercenarySquadPlayerCell")
end

function FestivalActivitiesMercenarySquadCircleTaskNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesMercenarySquadCircleTaskNode_ui

