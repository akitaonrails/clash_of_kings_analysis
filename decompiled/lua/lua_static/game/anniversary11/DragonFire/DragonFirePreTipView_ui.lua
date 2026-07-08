----------------------------
-- Author: Elex
-- Date: 2026-05-22 Friday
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
local DragonFirePreTipView_ui = class("DragonFirePreTipView_ui")

--#ui propertys


--#function
function DragonFirePreTipView_ui:create(owner, viewType, paramTable)
	local ret = DragonFirePreTipView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonFirePreTipView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonFirePreTipView_ui:initLang()
	LabelSmoker:setText(self.m_ruleLabel, "52525637")
	ButtonSmoker:setText(self.m_btnOK, "101313")
end

function DragonFirePreTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFirePreTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonFirePreTipView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function DragonFirePreTipView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonFirePreTipView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return DragonFirePreTipView_ui

