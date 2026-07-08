----------------------------
-- Author: Elex
-- Date: 2019-04-09 Tuesday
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
local FestivalActivitiesAllyRecallCell_v2_ui = class("FestivalActivitiesAllyRecallCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesAllyRecallCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesAllyRecallCell_v2_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesAllyRecallCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesAllyRecallCell_v2_ui:initLang()
end

function FestivalActivitiesAllyRecallCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesAllyRecallCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesAllyRecallCell_v2_ui

