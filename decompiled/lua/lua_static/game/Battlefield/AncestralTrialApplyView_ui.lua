----------------------------
-- Author: Elex
-- Date: 2018-07-18 Wednesday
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
local AncestralTrialApplyView_ui = class("AncestralTrialApplyView_ui")

--#ui propertys


--#function
function AncestralTrialApplyView_ui:create(owner, viewType)
	local ret = AncestralTrialApplyView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralApplyForView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialApplyView_ui:initLang()
end

function AncestralTrialApplyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialApplyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialApplyView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return AncestralTrialApplyView_ui

