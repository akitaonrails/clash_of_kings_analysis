----------------------------
-- Author: Elex
-- Date: 2021-02-01 Monday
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
local DragonBattleS8QuizBetDonateCell_ui = class("DragonBattleS8QuizBetDonateCell_ui")

--#ui propertys


--#function
function DragonBattleS8QuizBetDonateCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8QuizBetDonateCell_ui.new()
	CustomUtility:LoadUi("DragonBattleS8QuizBetDonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8QuizBetDonateCell_ui:initLang()
end

function DragonBattleS8QuizBetDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8QuizBetDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8QuizBetDonateCell_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function DragonBattleS8QuizBetDonateCell_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return DragonBattleS8QuizBetDonateCell_ui

