----------------------------
-- Author: Elex
-- Date: 2019-07-19 Friday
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
local integrateFirstChargeCell_ui = class("integrateFirstChargeCell_ui")

--#ui propertys


--#function
function integrateFirstChargeCell_ui:create(owner, viewType, paramTable)
	local ret = integrateFirstChargeCell_ui.new()
	CustomUtility:LoadUi("integrateFirstChargeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateFirstChargeCell_ui:initLang()
end

function integrateFirstChargeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateFirstChargeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return integrateFirstChargeCell_ui

