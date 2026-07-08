----------------------------
-- Author: Elex
-- Date: 2023-06-27 Tuesday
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
local AllStoreIconCell_ui = class("AllStoreIconCell_ui")

--#ui propertys


--#function
function AllStoreIconCell_ui:create(owner, viewType, paramTable)
	local ret = AllStoreIconCell_ui.new()
	CustomUtility:LoadUi("AllStoreIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreIconCell_ui:initLang()
end

function AllStoreIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllStoreIconCell_ui

