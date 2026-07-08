----------------------------
-- Author: Elex
-- Date: 2020-12-23 Wednesday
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
local DragonBattleS8ChampionNextMatchView_ui = class("DragonBattleS8ChampionNextMatchView_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionNextMatchView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionNextMatchView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionNextMatchView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8ChampionNextMatchView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200382")
	LabelSmoker:setText(self.m_lblFinalTitle, "10200459")
	LabelSmoker:setText(self.m_lblTitle3, "149254")
	ButtonSmoker:setText(self.m_btnLeft, "10200402")
	ButtonSmoker:setText(self.m_btnRight, "10200403")
	ButtonSmoker:setText(self.m_btnManager, "140043")
	ButtonSmoker:setText(self.m_btnJoin, "4514015")
	ButtonSmoker:setText(self.m_btnSelectTime, "140274")
end

function DragonBattleS8ChampionNextMatchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionNextMatchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ChampionNextMatchView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:onLiveClickBlue(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLiveClickBlue", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:onLiveClickRed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLiveClickRed", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:onClickManagerBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickManagerBtn", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:onClickJoinBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoinBtn", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:onClickSelectTimeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelectTimeBtn", pSender, event)
end

function DragonBattleS8ChampionNextMatchView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.dragonBattle.S8.DragonBattleS8ChampionNextMatchCell", 1, 5, "DragonBattleS8ChampionNextMatchCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.dragonBattle.S8.DragonBattleS8ChampionNextMatchCell", 1, 5, "DragonBattleS8ChampionNextMatchCell")
end

function DragonBattleS8ChampionNextMatchView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8ChampionNextMatchView_ui

