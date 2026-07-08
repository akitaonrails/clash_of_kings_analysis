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
local AncestralTrialVoteView_ui = class("AncestralTrialVoteView_ui")

--#ui propertys


--#function
function AncestralTrialVoteView_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialVoteView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralVoteView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialVoteView_ui:initLang()
end

function AncestralTrialVoteView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialVoteView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialVoteView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AncestralTrialVoteView_ui:onClickBtnOption(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOption", pSender, event)
end

function AncestralTrialVoteView_ui:onClickBtnOption(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOption", pSender, event)
end

function AncestralTrialVoteView_ui:onClickBtnOption(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOption", pSender, event)
end

function AncestralTrialVoteView_ui:onClickBtnOption(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOption", pSender, event)
end

function AncestralTrialVoteView_ui:onClickBtnSubmit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSubmit", pSender, event)
end

return AncestralTrialVoteView_ui

