----------------------------
-- Author: Elex
-- Date: 2019-01-11 Friday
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
local TrainingTroopsInfoCell_ui = class("TrainingTroopsInfoCell_ui")

--#ui propertys


--#function
function TrainingTroopsInfoCell_ui:create(owner, viewType, paramTable)
	local ret = TrainingTroopsInfoCell_ui.new()
	CustomUtility:LoadUi("TrainingTroopsInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TrainingTroopsInfoCell_ui:initLang()
end

function TrainingTroopsInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TrainingTroopsInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TrainingTroopsInfoCell_ui

