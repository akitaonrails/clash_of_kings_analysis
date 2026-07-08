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
local DragonBattleS11ChampionView_ui = class("DragonBattleS11ChampionView_ui")

--#ui propertys


--#function
function DragonBattleS11ChampionView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11ChampionView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11ChampionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11ChampionView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200382")
	LabelSmoker:setText(self.m_lblDesc, "52525631")
	MarqueeSmoker:setText(self.m_pLabelRecordList, "52525567")
	MarqueeSmoker:setText(self.m_pLabelRuleList, "52525526")
	MarqueeSmoker:setText(self.m_pLabelRank, "52665921")
end

function DragonBattleS11ChampionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11ChampionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11ChampionView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS11ChampionView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function DragonBattleS11ChampionView_ui:onClickRecordBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecordBtn", pSender, event)
end

function DragonBattleS11ChampionView_ui:onClickRuleBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRuleBtn", pSender, event)
end

function DragonBattleS11ChampionView_ui:onClickRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn", pSender, event)
end

return DragonBattleS11ChampionView_ui

