----------------------------
-- Author: Elex
-- Date: 2018-08-02 Thursday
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
local AncestralTrialResultCell_ui = class("AncestralTrialResultCell_ui")

--#ui propertys


--#function
function AncestralTrialResultCell_ui:create(owner, viewType)
	local ret = AncestralTrialResultCell_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralResultCell.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialResultCell_ui:initLang()
end

function AncestralTrialResultCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialResultCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralTrialResultCell_ui

