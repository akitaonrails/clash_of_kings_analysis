----------------------------
-- Author: Elex
-- Date: 2018-08-20 Monday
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
local AncestralTrialTopHelpView_ui = class("AncestralTrialTopHelpView_ui")

--#ui propertys


--#function
function AncestralTrialTopHelpView_ui:create(owner, viewType)
	local ret = AncestralTrialTopHelpView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattlefieldAncestralTopHelpView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialTopHelpView_ui:initLang()
end

function AncestralTrialTopHelpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialTopHelpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestralTrialTopHelpView_ui

