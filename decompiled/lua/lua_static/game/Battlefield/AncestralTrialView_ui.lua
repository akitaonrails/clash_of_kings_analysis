----------------------------
-- Author: Elex
-- Date: 2018-12-21 Friday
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
local AncestralTrialView_ui = class("AncestralTrialView_ui")

--#ui propertys


--#function
function AncestralTrialView_ui:create(owner, viewType, paramTable)
	local ret = AncestralTrialView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("BattlefieldAncestralView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialView_ui:initLang()
end

function AncestralTrialView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function AncestralTrialView_ui:onClickBtnVideo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVideo", pSender, event)
end

function AncestralTrialView_ui:onShareBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareBtnClick", pSender, event)
end

function AncestralTrialView_ui:onBoxButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButtonClick", pSender, event)
end

function AncestralTrialView_ui:onBoxButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButtonClick", pSender, event)
end

function AncestralTrialView_ui:onRecordButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecordButtonClick", pSender, event)
end

function AncestralTrialView_ui:onRecordButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecordButtonClick", pSender, event)
end

function AncestralTrialView_ui:onShopButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopButtonClick", pSender, event)
end

function AncestralTrialView_ui:onShopButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopButtonClick", pSender, event)
end

function AncestralTrialView_ui:onGoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoButtonClick", pSender, event)
end

return AncestralTrialView_ui

