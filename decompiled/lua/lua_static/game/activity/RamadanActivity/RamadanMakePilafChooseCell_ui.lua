----------------------------
-- Author: Elex
-- Date: 2019-04-16 Tuesday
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
local RamadanMakePilafChooseCell_ui = class("RamadanMakePilafChooseCell_ui")

--#ui propertys


--#function
function RamadanMakePilafChooseCell_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafChooseCell_ui.new()
	CustomUtility:LoadUi("RamadanMakePilafChooseCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanMakePilafChooseCell_ui:initLang()
end

function RamadanMakePilafChooseCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafChooseCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RamadanMakePilafChooseCell_ui

