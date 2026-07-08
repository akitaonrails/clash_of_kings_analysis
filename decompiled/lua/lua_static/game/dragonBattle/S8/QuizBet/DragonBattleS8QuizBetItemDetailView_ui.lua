----------------------------
-- Author: Elex
-- Date: 2021-11-17 Wednesday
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
local DragonBattleS8QuizBetItemDetailView_ui = class("DragonBattleS8QuizBetItemDetailView_ui")

--#ui propertys


--#function
function DragonBattleS8QuizBetItemDetailView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8QuizBetItemDetailView_ui.new()
	CustomUtility:LoadUi("DragonBattleS8QuizBetItemDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8QuizBetItemDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "10200683")
	LabelSmoker:setText(self.m_lblTitle1, "115235")
end

function DragonBattleS8QuizBetItemDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8QuizBetItemDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8QuizBetItemDetailView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS8QuizBetItemDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetItemDetailCell", 1, 5, "DragonBattleS8QuizBetItemDetailCell")
end

function DragonBattleS8QuizBetItemDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8QuizBetItemDetailView_ui

