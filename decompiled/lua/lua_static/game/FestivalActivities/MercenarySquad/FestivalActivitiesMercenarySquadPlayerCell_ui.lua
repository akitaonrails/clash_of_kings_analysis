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
local FestivalActivitiesMercenarySquadPlayerCell_ui = class("FestivalActivitiesMercenarySquadPlayerCell_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadPlayerCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadPlayerCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadPlayerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesMercenarySquadPlayerCell_ui:initLang()
end

function FestivalActivitiesMercenarySquadPlayerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadPlayerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesMercenarySquadPlayerCell_ui

