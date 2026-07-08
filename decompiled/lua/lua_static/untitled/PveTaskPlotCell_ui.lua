----------------------------
-- Author: Elex
-- Date: 2023-12-14 Thursday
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
local PveTaskPlotCell_ui = class("PveTaskPlotCell_ui")

--#ui propertys


--#function
function PveTaskPlotCell_ui:create(owner, viewType, paramTable)
	local ret = PveTaskPlotCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("PveTaskPlotCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveTaskPlotCell_ui:initLang()
end

function PveTaskPlotCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveTaskPlotCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PveTaskPlotCell_ui

