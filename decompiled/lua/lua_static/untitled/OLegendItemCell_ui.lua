----------------------------
-- Author: Elex
-- Date: 2025-02-25 Tuesday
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
local OLegendItemCell_ui = class("OLegendItemCell_ui")

--#ui propertys


--#function
function OLegendItemCell_ui:create(owner, viewType, paramTable)
	local ret = OLegendItemCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendItemCell_ui:initLang()
end

function OLegendItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OLegendItemCell_ui

