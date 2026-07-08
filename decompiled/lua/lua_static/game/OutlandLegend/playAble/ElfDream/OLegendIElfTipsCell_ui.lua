----------------------------
-- Author: Elex
-- Date: 2025-03-14 Friday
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
local OLegendIElfTipsCell_ui = class("OLegendIElfTipsCell_ui")

--#ui propertys


--#function
function OLegendIElfTipsCell_ui:create(owner, viewType, paramTable)
	local ret = OLegendIElfTipsCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendIElfTipsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendIElfTipsCell_ui:initLang()
end

function OLegendIElfTipsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendIElfTipsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OLegendIElfTipsCell_ui

