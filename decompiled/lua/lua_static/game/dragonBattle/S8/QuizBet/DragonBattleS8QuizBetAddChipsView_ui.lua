----------------------------
-- Author: Elex
-- Date: 2021-02-02 Tuesday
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
local DragonBattleS8QuizBetAddChipsView_ui = class("DragonBattleS8QuizBetAddChipsView_ui")

--#ui propertys


--#function
function DragonBattleS8QuizBetAddChipsView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8QuizBetAddChipsView_ui.new()
	CustomUtility:LoadUi("DragonBattleS8QuizBetAddChipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8QuizBetAddChipsView_ui:initLang()
	LabelSmoker:setText(self.m_desLabel5, "10200689")
	ButtonSmoker:setText(self.m_btnAdd, "10200690")
end

function DragonBattleS8QuizBetAddChipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8QuizBetAddChipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8QuizBetAddChipsView_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function DragonBattleS8QuizBetAddChipsView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function DragonBattleS8QuizBetAddChipsView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return DragonBattleS8QuizBetAddChipsView_ui

