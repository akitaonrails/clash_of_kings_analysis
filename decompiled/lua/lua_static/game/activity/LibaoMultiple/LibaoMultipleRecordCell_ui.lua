----------------------------
-- Author: Elex
-- Date: 2023-06-25 Sunday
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
local LibaoMultipleRecordCell_ui = class("LibaoMultipleRecordCell_ui")

--#ui propertys


--#function
function LibaoMultipleRecordCell_ui:create(owner, viewType, paramTable)
	local ret = LibaoMultipleRecordCell_ui.new()
	CustomUtility:LoadUi("LibaoMultipleRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LibaoMultipleRecordCell_ui:initLang()
end

function LibaoMultipleRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LibaoMultipleRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LibaoMultipleRecordCell_ui

