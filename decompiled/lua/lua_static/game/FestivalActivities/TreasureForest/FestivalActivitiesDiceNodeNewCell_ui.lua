----------------------------
-- Author: Elex
-- Date: 2020-04-23 Thursday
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
local FestivalActivitiesDiceNodeNewCell_ui = class("FestivalActivitiesDiceNodeNewCell_ui")

--#ui propertys


--#function
function FestivalActivitiesDiceNodeNewCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDiceNodeNewCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesDiceNodeNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesDiceNodeNewCell_ui:initLang()
end

function FestivalActivitiesDiceNodeNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDiceNodeNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesDiceNodeNewCell_ui

