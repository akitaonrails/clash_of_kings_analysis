----------------------------
-- Author: Elex
-- Date: 2018-07-04 Wednesday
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
local AncestralTrialGoView_ui = class("AncestralTrialGoView_ui")

--#ui propertys


--#function
function AncestralTrialGoView_ui:create(owner, viewType)
	local ret = AncestralTrialGoView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralGoView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialGoView_ui:initLang()
end

function AncestralTrialGoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialGoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialGoView_ui:onGoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoButtonClick", pSender, event)
end

function AncestralTrialGoView_ui:onRejectButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRejectButtonClick", pSender, event)
end

return AncestralTrialGoView_ui

