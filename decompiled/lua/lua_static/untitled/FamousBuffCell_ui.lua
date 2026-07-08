----------------------------
-- Author: Elex
-- Date: 2023-11-22 Wednesday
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
local FamousBuffCell_ui = class("FamousBuffCell_ui")

--#ui propertys


--#function
function FamousBuffCell_ui:create(owner, viewType, paramTable)
	local ret = FamousBuffCell_ui.new()
	CustomUtility:LoadUi("FamousBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FamousBuffCell_ui:initLang()
end

function FamousBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FamousBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FamousBuffCell_ui

