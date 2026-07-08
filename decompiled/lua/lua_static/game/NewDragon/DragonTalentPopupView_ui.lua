----------------------------
-- Author: Elex
-- Date: 2022-11-11 Friday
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
local DragonTalentPopupView_ui = class("DragonTalentPopupView_ui")

--#ui propertys


--#function
function DragonTalentPopupView_ui:create(owner, viewType, paramTable)
	local ret = DragonTalentPopupView_ui.new()
	CustomUtility:LoadUi("DragonTalentPopupView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTalentPopupView_ui:initLang()
	LabelSmoker:setText(self.m_skillTitleLabel, "164820")
end

function DragonTalentPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTalentPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTalentPopupView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonTalentPopupView_ui:onAddResButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResButton1Click", pSender, event)
end

function DragonTalentPopupView_ui:onAddResButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResButton2Click", pSender, event)
end

function DragonTalentPopupView_ui:onAddResButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResButton3Click", pSender, event)
end

function DragonTalentPopupView_ui:onProSubButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onProSubButtonClick", pSender, event)
end

function DragonTalentPopupView_ui:onProAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onProAddButtonClick", pSender, event)
end

function DragonTalentPopupView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return DragonTalentPopupView_ui

