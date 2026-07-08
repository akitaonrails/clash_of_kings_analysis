----------------------------
-- Author: Elex
-- Date: 2020-12-14 Monday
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
local DragonBattleS8ChampionAreaView_ui = class("DragonBattleS8ChampionAreaView_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionAreaView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionAreaView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionAreaView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ChampionAreaView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200382")
	ButtonSmoker:setText(self.m_btnWin, "10200402")
	ButtonSmoker:setText(self.m_btnLose, "10200403")
end

function DragonBattleS8ChampionAreaView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionAreaView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ChampionAreaView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8ChampionAreaView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function DragonBattleS8ChampionAreaView_ui:onClickWinBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWinBtn", pSender, event)
end

function DragonBattleS8ChampionAreaView_ui:onClickLoseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLoseBtn", pSender, event)
end

return DragonBattleS8ChampionAreaView_ui

