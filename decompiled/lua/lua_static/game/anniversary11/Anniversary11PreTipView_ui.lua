----------------------------
-- Author: Elex
-- Date: 2025-12-03 Wednesday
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
local Anniversary11PreTipView_ui = class("Anniversary11PreTipView_ui")

--#ui propertys


--#function
function Anniversary11PreTipView_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11PreTipView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("Anniversary11PreTipView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary11PreTipView_ui:initLang()
	LabelSmoker:setText(self.m_ruleLabel, "52525637")
	ButtonSmoker:setText(self.m_btnOK, "101313")
end

function Anniversary11PreTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11PreTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary11PreTipView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function Anniversary11PreTipView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function Anniversary11PreTipView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return Anniversary11PreTipView_ui

