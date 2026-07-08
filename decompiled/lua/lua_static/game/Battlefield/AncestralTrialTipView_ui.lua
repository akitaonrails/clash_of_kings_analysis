----------------------------
-- Author: Elex
-- Date: 2018-08-22 Wednesday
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
local AncestralTrialTipView_ui = class("AncestralTrialTipView_ui")

--#ui propertys


--#function
function AncestralTrialTipView_ui:create(owner, viewType)
	local ret = AncestralTrialTipView_ui.new()
	CustomUtility:LoadUi("BattlefieldAncestralTipView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestralTrialTipView_ui:initLang()
end

function AncestralTrialTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestralTrialTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestralTrialTipView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AncestralTrialTipView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function AncestralTrialTipView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

function AncestralTrialTipView_ui:onClickBtnNoShow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNoShow", pSender, event)
end

return AncestralTrialTipView_ui

