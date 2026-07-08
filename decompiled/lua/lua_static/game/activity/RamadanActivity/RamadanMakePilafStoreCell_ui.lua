----------------------------
-- Author: Elex
-- Date: 2025-10-13 Monday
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
local RamadanMakePilafStoreCell_ui = class("RamadanMakePilafStoreCell_ui")

--#ui propertys


--#function
function RamadanMakePilafStoreCell_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafStoreCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("RamadanMakePilafStoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanMakePilafStoreCell_ui:initLang()
end

function RamadanMakePilafStoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafStoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RamadanMakePilafStoreCell_ui

