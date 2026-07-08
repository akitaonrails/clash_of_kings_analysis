----------------------------
-- Author: Elex
-- Date: 2023-11-21 Tuesday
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
local TreeBuffCell_ui = class("TreeBuffCell_ui")

--#ui propertys


--#function
function TreeBuffCell_ui:create(owner, viewType, paramTable)
	local ret = TreeBuffCell_ui.new()
	CustomUtility:LoadUi("TreeBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreeBuffCell_ui:initLang()
end

function TreeBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreeBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TreeBuffCell_ui

