----------------------------
-- Author: Elex
-- Date: 2020-12-01 Tuesday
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
local MagicIndexLabelCell_ui = class("MagicIndexLabelCell_ui")

--#ui propertys


--#function
function MagicIndexLabelCell_ui:create(owner, viewType, paramTable)
	local ret = MagicIndexLabelCell_ui.new()
	CustomUtility:LoadUi("MagicIndexLabelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicIndexLabelCell_ui:initLang()
end

function MagicIndexLabelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicIndexLabelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MagicIndexLabelCell_ui

