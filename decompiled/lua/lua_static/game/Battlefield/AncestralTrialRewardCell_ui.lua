----------------------------
-- Author: Elex
-- Date: 2018-07-02 Monday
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
local AncestralTrialRewardCell_ui = class("AncestralTrialRewardCell_ui")

--#ui propertys


--#function
function AncestralTrialRewardCell_ui:create(owner, viewType)
	local ret = AncestralTrialRewardCell_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralRewardCell.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialRewardCell_ui:initLang()
end

function AncestralTrialRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralTrialRewardCell_ui

