----------------------------
-- Author: Elex
-- Date: 2018-11-05 Monday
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
local AncestralTrialHelpView_ui = class("AncestralTrialHelpView_ui")

--#ui propertys


--#function
function AncestralTrialHelpView_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialHelpView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralHelpView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialHelpView_ui:initLang()
end

function AncestralTrialHelpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialHelpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialHelpView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AncestralTrialHelpView_ui:onClickBtnVote(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVote", pSender, event)
end

return AncestralTrialHelpView_ui

