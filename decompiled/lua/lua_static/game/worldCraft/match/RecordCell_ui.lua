----------------------------
-- Author: Elex
-- Date: 2020-06-04 Thursday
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
local RecordCell_ui = class("RecordCell_ui")

--#ui propertys


--#function
function RecordCell_ui:create(owner, viewType, paramTable)
	local ret = RecordCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RecordCell_ui:initLang()
end

function RecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RecordCell_ui

