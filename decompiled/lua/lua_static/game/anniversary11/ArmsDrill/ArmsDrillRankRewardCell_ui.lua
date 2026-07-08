----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local ArmsDrillRankRewardCell_ui = class("ArmsDrillRankRewardCell_ui")

--#ui propertys


--#function
function ArmsDrillRankRewardCell_ui:create(owner, viewType, paramTable)
	local ret = ArmsDrillRankRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ArmsDrillRankRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmsDrillRankRewardCell_ui:initLang()
end

function ArmsDrillRankRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmsDrillRankRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArmsDrillRankRewardCell_ui

