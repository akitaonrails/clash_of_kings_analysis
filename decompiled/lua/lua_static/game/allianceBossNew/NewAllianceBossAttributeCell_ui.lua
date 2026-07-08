----------------------------
-- Author: Elex
-- Date: 2026-01-30 Friday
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
local NewAllianceBossAttributeCell_ui = class("NewAllianceBossAttributeCell_ui")

--#ui propertys


--#function
function NewAllianceBossAttributeCell_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossAttributeCell_ui.new()
	CustomUtility:LoadUi("NewAllianceBossAttributeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossAttributeCell_ui:initLang()
end

function NewAllianceBossAttributeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossAttributeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewAllianceBossAttributeCell_ui

