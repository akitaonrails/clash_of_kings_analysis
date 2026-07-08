----------------------------
-- Author: Elex
-- Date: 2018-08-15 Wednesday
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
local AncestralTrialRecordCell_ui = class("AncestralTrialRecordCell_ui")

--#ui propertys


--#function
function AncestralTrialRecordCell_ui:create(owner, viewType)
	local ret = AncestralTrialRecordCell_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralRecordCell.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialRecordCell_ui:initLang()
end

function AncestralTrialRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralTrialRecordCell_ui

