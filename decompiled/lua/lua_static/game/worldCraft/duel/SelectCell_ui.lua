----------------------------
-- Author: Elex
-- Date: 2020-06-02 Tuesday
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
local SelectCell_ui = class("SelectCell_ui")

--#ui propertys


--#function
function SelectCell_ui:create(owner, viewType, paramTable)
	local ret = SelectCell_ui.new()
	CustomUtility:LoadUi("WorldCraftSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SelectCell_ui:initLang()
end

function SelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SelectCell_ui

