----------------------------
-- Author: Elex
-- Date: 2018-03-12 Monday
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
local DragonSkillLevelPopupView_ui = class("DragonSkillLevelPopupView_ui")

--#ui propertys


--#function
function DragonSkillLevelPopupView_ui:create(owner, viewType)
	local ret = DragonSkillLevelPopupView_ui.new()
	CustomUtility:LoadUi("DragonSkillLevelPopupView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillLevelPopupView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "139282")
	LabelSmoker:setText(self.m_desLabel, "139283")
	LabelSmoker:setText(self.m_colorLabel1, "139288")
	LabelSmoker:setText(self.m_colorLabel2, "139287")
	LabelSmoker:setText(self.m_colorLabel3, "139286")
	LabelSmoker:setText(self.m_colorLabel4, "139285")
	LabelSmoker:setText(self.m_colorLabel5, "139284")
	LabelSmoker:setText(self.m_allLabel, "139290")
	ButtonSmoker:setText(self.m_okButton, "139289")
end

function DragonSkillLevelPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillLevelPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillLevelPopupView_ui:onColButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onColButton1Click", pSender, event)
end

function DragonSkillLevelPopupView_ui:onColButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onColButton2Click", pSender, event)
end

function DragonSkillLevelPopupView_ui:onColButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onColButton3Click", pSender, event)
end

function DragonSkillLevelPopupView_ui:onColButton4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onColButton4Click", pSender, event)
end

function DragonSkillLevelPopupView_ui:onColButton5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onColButton5Click", pSender, event)
end

function DragonSkillLevelPopupView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function DragonSkillLevelPopupView_ui:onAllButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllButtonClick", pSender, event)
end

return DragonSkillLevelPopupView_ui

