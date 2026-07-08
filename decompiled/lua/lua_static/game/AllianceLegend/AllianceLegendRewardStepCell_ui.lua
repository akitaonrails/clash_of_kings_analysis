----------------------------
-- Author: Elex
-- Date: 2018-03-19 Monday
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
local AllianceLegendRewardStepCell_ui = class("AllianceLegendRewardStepCell_ui")

--#ui propertys


--#function
function AllianceLegendRewardStepCell_ui:create(owner, viewType)
	local ret = AllianceLegendRewardStepCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AllianceLegendRewardStepCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceLegendRewardStepCell_ui:initLang()
end

function AllianceLegendRewardStepCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendRewardStepCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceLegendRewardStepCell_ui

