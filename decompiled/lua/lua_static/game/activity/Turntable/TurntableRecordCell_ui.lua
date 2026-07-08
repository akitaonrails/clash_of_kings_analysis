----------------------------
-- Author: Elex
-- Date: 2019-04-09 Tuesday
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
local TurntableRecordCell_ui = class("TurntableRecordCell_ui")

--#ui propertys


--#function
function TurntableRecordCell_ui:create(owner, viewType, paramTable)
	local ret = TurntableRecordCell_ui.new()
	CustomUtility:LoadUi("TurntableRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TurntableRecordCell_ui:initLang()
end

function TurntableRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TurntableRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TurntableRecordCell_ui

