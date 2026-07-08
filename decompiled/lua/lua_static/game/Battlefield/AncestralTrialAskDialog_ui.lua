----------------------------
-- Author: Elex
-- Date: 2018-08-08 Wednesday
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
local AncestralTrialAskDialog_ui = class("AncestralTrialAskDialog_ui")

--#ui propertys


--#function
function AncestralTrialAskDialog_ui:create(owner, viewType)
	local ret = AncestralTrialAskDialog_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralAskDialog.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialAskDialog_ui:initLang()
end

function AncestralTrialAskDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialAskDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialAskDialog_ui:onClickBtnYes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnYes", pSender, event)
end

function AncestralTrialAskDialog_ui:onClickBtnNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNo", pSender, event)
end

return AncestralTrialAskDialog_ui

