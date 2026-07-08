----------------------------
-- Author: Elex
-- Date: 2019-02-26 Tuesday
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
local integrateKingRoadTabCell_ui = class("integrateKingRoadTabCell_ui")

--#ui propertys


--#function
function integrateKingRoadTabCell_ui:create(owner, viewType, paramTable)
	local ret = integrateKingRoadTabCell_ui.new()
	CustomUtility:LoadUi("integrateKingRoadTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateKingRoadTabCell_ui:initLang()
end

function integrateKingRoadTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateKingRoadTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return integrateKingRoadTabCell_ui

