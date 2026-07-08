----------------------------
-- Author: Elex
-- Date: 2025-06-06 Friday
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
local ArmsDrillBoxRewardCell_ui = class("ArmsDrillBoxRewardCell_ui")

--#ui propertys


--#function
function ArmsDrillBoxRewardCell_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillBoxRewardCell_ui.new()
	CustomUtility:LoadUi("ArmsDrillBoxRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmsDrillBoxRewardCell_ui:initLang()
end

function ArmsDrillBoxRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillBoxRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArmsDrillBoxRewardCell_ui

