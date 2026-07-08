----------------------------
-- Author: Elex
-- Date: 2020-04-13 Monday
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
local FestivalActivitiesMercenarySquadTaskListCell_ui = class("FestivalActivitiesMercenarySquadTaskListCell_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadTaskListCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadTaskListCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadTaskListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesMercenarySquadTaskListCell_ui:initLang()
	LabelSmoker:setText(self.m_lblDes4, "107519")
	LabelSmoker:setText(self.m_lblDes5, "115306")
end

function FestivalActivitiesMercenarySquadTaskListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadTaskListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesMercenarySquadTaskListCell_ui

