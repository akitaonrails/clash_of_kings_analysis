----------------------------
-- Author: Elex
-- Date: 2023-12-22 Friday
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
local PveTaskPlotGroupLayer_ui = class("PveTaskPlotGroupLayer_ui")

--#ui propertys


--#function
function PveTaskPlotGroupLayer_ui:create(owner, viewType, paramTable)
	local ret = PveTaskPlotGroupLayer_ui.new()
	CustomUtility:LoadUi("PveTaskPlotGroupLayer.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveTaskPlotGroupLayer_ui:initLang()
end

function PveTaskPlotGroupLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveTaskPlotGroupLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveTaskPlotGroupLayer_ui:(pSender, event)
	ButtonSmoker:forwardFunction(self, "", pSender, event)
end

function PveTaskPlotGroupLayer_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function PveTaskPlotGroupLayer_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

return PveTaskPlotGroupLayer_ui

