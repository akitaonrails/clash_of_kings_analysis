----------------------------
-- Author: Elex
-- Date: 2023-06-30 Friday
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
local PVERoleAttributeCell_ui = class("PVERoleAttributeCell_ui")

--#ui propertys


--#function
function PVERoleAttributeCell_ui:create(owner, viewType, paramTable)
	local ret = PVERoleAttributeCell_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("PVERoleAttributeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVERoleAttributeCell_ui:initLang()
end

function PVERoleAttributeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVERoleAttributeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PVERoleAttributeCell_ui

