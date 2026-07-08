----------------------------
-- Author: Elex
-- Date: 2026-03-13 Friday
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
local BattleView_ui = class("BattleView_ui")

--#ui propertys


--#function
function BattleView_ui:create(owner, viewType, paramTable)
	local ret = BattleView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(306, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(600, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MarchForLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "105150")
	MarqueeSmoker:setText(self.m_keysDes, "3200012")
end

function BattleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleView_ui:onClickHeroBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroBtn", pSender, event)
end

function BattleView_ui:onClickDelHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelHero", pSender, event)
end

function BattleView_ui:onClickDragonBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDragonBtn", pSender, event)
end

function BattleView_ui:onClickDelDragon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelDragon", pSender, event)
end

function BattleView_ui:onClickAormation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAormation", pSender, event)
end

function BattleView_ui:onClickDelBook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelBook", pSender, event)
end

function BattleView_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function BattleView_ui:onClickBuffIconNode(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuffIconNode", pSender, event)
end

function BattleView_ui:onClickCityLvBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCityLvBtn", pSender, event)
end

function BattleView_ui:onClickDragonWordsBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDragonWordsBtn", pSender, event)
end

function BattleView_ui:onClickOneKeyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOneKeyBtn", pSender, event)
end

function BattleView_ui:onClickOneKeyBuffBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOneKeyBuffBtn", pSender, event)
end

function BattleView_ui:onClickSoildersSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSoildersSet", pSender, event)
end

function BattleView_ui:onClickBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuff", pSender, event)
end

function BattleView_ui:onClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill", pSender, event)
end

function BattleView_ui:onClickTrainJumpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTrainJumpBtn", pSender, event)
end

function BattleView_ui:onClickHealJumpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHealJumpBtn", pSender, event)
end

function BattleView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function BattleView_ui:onClickQuickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuickBtn", pSender, event)
end

function BattleView_ui:onClickMarchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchBtn", pSender, event)
end

function BattleView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function BattleView_ui:onAddStamineClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddStamineClick", pSender, event)
end

function BattleView_ui:onClickMarchTypeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchTypeBtn", pSender, event)
end

function BattleView_ui:onClickMarchLoadBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchLoadBtn", pSender, event)
end

function BattleView_ui:onClickMarchLevelBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchLevelBtn", pSender, event)
end

function BattleView_ui:onClickMarchSpeedBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchSpeedBtn", pSender, event)
end

function BattleView_ui:onClickMarchPropBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchPropBtn", pSender, event)
end

function BattleView_ui:onClickMarchSystemRecBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchSystemRecBtn", pSender, event)
end

function BattleView_ui:onClickMarchInitiatorRecBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchInitiatorRecBtn", pSender, event)
end

function BattleView_ui:onClickFormatModeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormatModeBtn", pSender, event)
end

function BattleView_ui:onClickFormatPercentBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormatPercentBtn", pSender, event)
end

function BattleView_ui:onClickFormatAbsuoluteBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormatAbsuoluteBtn", pSender, event)
end

function BattleView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function BattleView_ui:onFormation5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation5Click", pSender, event)
end

function BattleView_ui:onFormation4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation4Click", pSender, event)
end

function BattleView_ui:onFormation3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation3Click", pSender, event)
end

function BattleView_ui:onFormation2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation2Click", pSender, event)
end

function BattleView_ui:onFormation1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation1Click", pSender, event)
end

function BattleView_ui:onFormationExternClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationExternClick", pSender, event)
end

function BattleView_ui:onFormation6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation6Click", pSender, event)
end

function BattleView_ui:onFormation7Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation7Click", pSender, event)
end

function BattleView_ui:onFormation8Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation8Click", pSender, event)
end

function BattleView_ui:onFormation9Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation9Click", pSender, event)
end

function BattleView_ui:onFormation10Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation10Click", pSender, event)
end

function BattleView_ui:onQuickSelect1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQuickSelect1Click", pSender, event)
end

function BattleView_ui:onQuickSelect2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQuickSelect2Click", pSender, event)
end

function BattleView_ui:onQuickSelect3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQuickSelect3Click", pSender, event)
end

function BattleView_ui:onQuickSelect4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQuickSelect4Click", pSender, event)
end

function BattleView_ui:onSvipHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSvipHelpClick", pSender, event)
end

function BattleView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return BattleView_ui

