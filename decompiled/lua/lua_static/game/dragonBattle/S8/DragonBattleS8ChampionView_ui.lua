----------------------------
-- Author: Elex
-- Date: 2023-10-24 Tuesday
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
local DragonBattleS8ChampionView_ui = class("DragonBattleS8ChampionView_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8ChampionView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200382")
	LabelSmoker:setText(self.m_lblTitle1, "10200418")
	LabelSmoker:setText(self.m_lblTitle2, "9201335")
	LabelSmoker:setText(self.m_lblTitle3, "9201335")
	ButtonSmoker:setText(self.m_btnRecord, "9711008")
end

function DragonBattleS8ChampionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ChampionView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8ChampionView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function DragonBattleS8ChampionView_ui:onClickRecordBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecordBtn", pSender, event)
end

function DragonBattleS8ChampionView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.DragonBattleS8ChampionGroupCell", 1, 5, "DragonBattleS8ChampionGroupCell")
end

function DragonBattleS8ChampionView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8ChampionView_ui

