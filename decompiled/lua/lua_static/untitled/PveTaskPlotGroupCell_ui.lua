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
local PveTaskPlotGroupCell_ui = class("PveTaskPlotGroupCell_ui")

--#ui propertys


--#function
function PveTaskPlotGroupCell_ui:create(owner, viewType, paramTable)
	local ret = PveTaskPlotGroupCell_ui.new()
	CustomUtility:LoadUi("PveTaskPlotGroupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveTaskPlotGroupCell_ui:initLang()
end

function PveTaskPlotGroupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveTaskPlotGroupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveTaskPlotGroupCell_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return PveTaskPlotGroupCell_ui

