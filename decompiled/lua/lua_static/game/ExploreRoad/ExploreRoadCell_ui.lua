----------------------------
-- Author: Elex
-- Date: 2021-04-13 Tuesday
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
local ExploreRoadCell_ui = class("ExploreRoadCell_ui")

--#ui propertys


--#function
function ExploreRoadCell_ui:create(owner, viewType, paramTable)
	local ret = ExploreRoadCell_ui.new()
	CustomUtility:LoadUi("ExploreRoadCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ExploreRoadCell_ui:initLang()
end

function ExploreRoadCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExploreRoadCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ExploreRoadCell_ui

