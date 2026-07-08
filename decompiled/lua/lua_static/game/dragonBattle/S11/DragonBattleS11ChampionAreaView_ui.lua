----------------------------
-- Author: Elex
-- Date: 2024-11-22 Friday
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
local DragonBattleS11ChampionAreaView_ui = class("DragonBattleS11ChampionAreaView_ui")

--#ui propertys


--#function
function DragonBattleS11ChampionAreaView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11ChampionAreaView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11ChampionAreaView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11ChampionAreaView_ui:initLang()
	LabelSmoker:setText(self.m_pLabeTop, "52525605")
	LabelSmoker:setText(self.m_labelTitle, "52525602")
	LabelSmoker:setText(self.m_btnWinlb, "10200402")
	LabelSmoker:setText(self.m_btnLoselb, "10200403")
	LabelSmoker:setText(self.m_guanzhanLabel, "52525567")
	LabelSmoker:setText(self.m_ruleLabel, "52575103")
	MarqueeSmoker:setText(self.m_pLabelDraw, "10200406")
end

function DragonBattleS11ChampionAreaView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11ChampionAreaView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11ChampionAreaView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS11ChampionAreaView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function DragonBattleS11ChampionAreaView_ui:onClickWinBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWinBtn", pSender, event)
end

function DragonBattleS11ChampionAreaView_ui:onClickLoseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLoseBtn", pSender, event)
end

function DragonBattleS11ChampionAreaView_ui:onClickRecordBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecordBtn", pSender, event)
end

function DragonBattleS11ChampionAreaView_ui:onRuleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRuleClick", pSender, event)
end

function DragonBattleS11ChampionAreaView_ui:onClickDrawBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDrawBtn", pSender, event)
end

return DragonBattleS11ChampionAreaView_ui

