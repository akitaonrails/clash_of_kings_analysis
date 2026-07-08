----------------------------
-- Author: Elex
-- Date: 2020-09-01 Tuesday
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
local TheHeavensFightPowerView_ui = class("TheHeavensFightPowerView_ui")

--#ui propertys


--#function
function TheHeavensFightPowerView_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensFightPowerView_ui.new()
	CustomUtility:LoadUi("TheHeavensFightPowerView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensFightPowerView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "173333")
	ButtonSmoker:setText(self.m_btnRecord, "623948")
	ButtonSmoker:setText(self.m_btnRule, "108730")
end

function TheHeavensFightPowerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensFightPowerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TheHeavensFightPowerView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function TheHeavensFightPowerView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function TheHeavensFightPowerView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function TheHeavensFightPowerView_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

function TheHeavensFightPowerView_ui:onClickRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRule", pSender, event)
end

return TheHeavensFightPowerView_ui

