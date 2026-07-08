----------------------------
-- Author: Elex
-- Date: 2025-10-25 Saturday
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
local HolyLandBattleMainView_ui = class("HolyLandBattleMainView_ui")

--#ui propertys


--#function
function HolyLandBattleMainView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBattleMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(600, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("HolyLandBattleMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandBattleMainView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "53107875")
	LabelSmoker:setText(self.m_timeText, "52248348")
	MarqueeSmoker:setText(self.m_keysDes, "3200012")
end

function HolyLandBattleMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBattleMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandBattleMainView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function HolyLandBattleMainView_ui:onClickHeroBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroBtn", pSender, event)
end

function HolyLandBattleMainView_ui:onClickDelHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelHero", pSender, event)
end

function HolyLandBattleMainView_ui:onClickDragonBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDragonBtn", pSender, event)
end

function HolyLandBattleMainView_ui:onClickDelDragon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelDragon", pSender, event)
end

function HolyLandBattleMainView_ui:onClickAormation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAormation", pSender, event)
end

function HolyLandBattleMainView_ui:onClickDelBook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelBook", pSender, event)
end

function HolyLandBattleMainView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function HolyLandBattleMainView_ui:onClickTrainJumpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTrainJumpBtn", pSender, event)
end

function HolyLandBattleMainView_ui:onClickHealJumpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHealJumpBtn", pSender, event)
end

function HolyLandBattleMainView_ui:onControlButton8(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton8", pSender, event)
end

function HolyLandBattleMainView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function HolyLandBattleMainView_ui:onClickQuickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuickBtn", pSender, event)
end

function HolyLandBattleMainView_ui:onClickMarchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchBtn", pSender, event)
end

function HolyLandBattleMainView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function HolyLandBattleMainView_ui:onAddStamineClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddStamineClick", pSender, event)
end

function HolyLandBattleMainView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation5Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation4Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation3Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation2Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation1Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormationExternClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationExternClick", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation6Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation7Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation7Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation8Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation8Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation9Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation9Click", pSender, event)
end

function HolyLandBattleMainView_ui:onFormation10Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation10Click", pSender, event)
end

function HolyLandBattleMainView_ui:onSvipHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSvipHelpClick", pSender, event)
end

return HolyLandBattleMainView_ui

