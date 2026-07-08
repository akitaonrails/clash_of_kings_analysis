----------------------------
-- Author: Elex
-- Date: 2023-11-23 Thursday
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
local PveTaskPlotDesCell_ui = class("PveTaskPlotDesCell_ui")

--#ui propertys


--#function
function PveTaskPlotDesCell_ui:create(owner, viewType, paramTable)
	local ret = PveTaskPlotDesCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("PveTaskPlotDesCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveTaskPlotDesCell_ui:initLang()
end

function PveTaskPlotDesCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveTaskPlotDesCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveTaskPlotDesCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return PveTaskPlotDesCell_ui

