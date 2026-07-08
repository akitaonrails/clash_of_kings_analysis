----------------------------
-- Author: Elex
-- Date: 2024-11-26 Tuesday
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
local DLSCodeAttributeCell_ui = class("DLSCodeAttributeCell_ui")

--#ui propertys


--#function
function DLSCodeAttributeCell_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeAttributeCell_ui.new()
	CustomUtility:LoadUi("DLSCodeAttributeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeAttributeCell_ui:initLang()
end

function DLSCodeAttributeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeAttributeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DLSCodeAttributeCell_ui

