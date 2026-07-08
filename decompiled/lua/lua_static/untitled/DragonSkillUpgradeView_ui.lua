----------------------------
-- Author: Elex
-- Date: 2025-06-09 Monday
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
local DragonSkillUpgradeView_ui = class("DragonSkillUpgradeView_ui")

--#ui propertys


--#function
function DragonSkillUpgradeView_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillUpgradeView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonSkillUpgradeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillUpgradeView_ui:initLang()
	LabelSmoker:setText(self.m_ResLabel, "139099")
	LabelSmoker:setText(self.m_gemFilterColor, "9711872")
	LabelSmoker:setText(self.m_labelGemColor0, "119048")
	LabelSmoker:setText(self.m_labelGemColor1, "119047")
	LabelSmoker:setText(self.m_labelGemColor2, "119046")
	LabelSmoker:setText(self.m_labelGemColor3, "119045")
	LabelSmoker:setText(self.m_labelGemColor4, "119044")
	LabelSmoker:setText(self.m_labelGemColor5, "119043")
	LabelSmoker:setText(self.m_gemFilterType, "670071")
	LabelSmoker:setText(self.m_labelSelectType1, "128000")
	LabelSmoker:setText(self.m_labelSelectType2, "128001")
	LabelSmoker:setText(self.m_labelSelectType3, "128002")
	LabelSmoker:setText(self.m_labelGemAllQuality, "139290")
	LabelSmoker:setText(self.m_labelGemAllKind, "139290")
	ButtonSmoker:setText(self.n_quickBtn, "105149")
	ButtonSmoker:setText(self.m_btnGemOk, "confirm")
end

function DragonSkillUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillUpgradeView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function DragonSkillUpgradeView_ui:onAddClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick1", pSender, event)
end

function DragonSkillUpgradeView_ui:onAddClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick2", pSender, event)
end

function DragonSkillUpgradeView_ui:onControlButton90(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton90", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickQuickLv(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuickLv", pSender, event)
end

function DragonSkillUpgradeView_ui:onSelectBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectBtnClick", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnColor6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor6", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnColor5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor5", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnColor4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor4", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnColor3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor3", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnColor2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor2", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnColor1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor1", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnSelectType1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectType1", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnSelectType2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectType2", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnSelectType3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectType3", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnAllQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAllQuality", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnAllKind(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAllKind", pSender, event)
end

function DragonSkillUpgradeView_ui:onClickBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOk", pSender, event)
end

return DragonSkillUpgradeView_ui

