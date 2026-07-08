----------------------------
-- Author: Elex
-- Date: 2025-06-23 Monday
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
local ArmsDrillAllianceSupportCell_ui = class("ArmsDrillAllianceSupportCell_ui")

--#ui propertys


--#function
function ArmsDrillAllianceSupportCell_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillAllianceSupportCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArmsDrillAllianceSupportCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmsDrillAllianceSupportCell_ui:initLang()
end

function ArmsDrillAllianceSupportCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillAllianceSupportCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmsDrillAllianceSupportCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return ArmsDrillAllianceSupportCell_ui

