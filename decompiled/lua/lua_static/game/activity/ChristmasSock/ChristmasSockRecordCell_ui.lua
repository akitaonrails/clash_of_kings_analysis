----------------------------
-- Author: Elex
-- Date: 2023-12-05 Tuesday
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
local ChristmasSockRecordCell_ui = class("ChristmasSockRecordCell_ui")

--#ui propertys


--#function
function ChristmasSockRecordCell_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockRecordCell_ui.new()
	CustomUtility:LoadUi("ChristmasSockeRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSockRecordCell_ui:initLang()
end

function ChristmasSockRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChristmasSockRecordCell_ui

