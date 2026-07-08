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
local FestivalActivitiesMercenarySquadTeamStatusNode_ui = class("FestivalActivitiesMercenarySquadTeamStatusNode_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadTeamStatusNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadTeamStatusNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadTeamStatusNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesMercenarySquadTeamStatusNode_ui:initLang()
	LabelSmoker:setText(self.m_lblTeamNum, "42804528")
	LabelSmoker:setText(self.m_lblTips1, "42804529")
	LabelSmoker:setText(self.m_lblTips2, "42804530")
	LabelSmoker:setText(self.m_lblTips3, "42804532")
	LabelSmoker:setText(self.m_lblTips4, "42804533")
	LabelSmoker:setText(self.m_lblTips5, "42804525")
	LabelSmoker:setText(self.m_lblTips6, "42804526")
	LabelSmoker:setText(self.m_lblTips7, "42804531")
end

function FestivalActivitiesMercenarySquadTeamStatusNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadTeamStatusNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesMercenarySquadTeamStatusNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listHeadTableView", "game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadPlayerCell", 0, 5, "FestivalActivitiesMercenarySquadPlayerCell")
end

function FestivalActivitiesMercenarySquadTeamStatusNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesMercenarySquadTeamStatusNode_ui

