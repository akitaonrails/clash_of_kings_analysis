----------------------------
-- Author: Elex
-- Date: 2025-07-09 Wednesday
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
local NewAStoreIconCell_ui = class("NewAStoreIconCell_ui")

--#ui propertys


--#function
function NewAStoreIconCell_ui:create(owner, viewType, paramTable)
	local ret = NewAStoreIconCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewAStoreIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAStoreIconCell_ui:initLang()
end

function NewAStoreIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAStoreIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewAStoreIconCell_ui

