----------------------------
-- Author: Elex
-- Date: 2021-05-10 Monday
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
local DragonBattleS8ChampionWinLoseGroupView_ui = class("DragonBattleS8ChampionWinLoseGroupView_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionWinLoseGroupView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionWinLoseGroupView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionWinLoseGroupView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8ChampionWinLoseGroupView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200382")
	LabelSmoker:setText(self.m_lblTitle1, "10200434")
	LabelSmoker:setText(self.m_lblWinTitle, "10200402")
	LabelSmoker:setText(self.m_lblLoseTitle, "10200403")
	LabelSmoker:setText(self.m_lblTitle3, "149254")
	ButtonSmoker:setText(self.m_btnReward, "171024")
	ButtonSmoker:setText(self.m_btnRecord, "9711008")
end

function DragonBattleS8ChampionWinLoseGroupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionWinLoseGroupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ChampionWinLoseGroupView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8ChampionWinLoseGroupView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function DragonBattleS8ChampionWinLoseGroupView_ui:onClickRewardBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardBtn", pSender, event)
end

function DragonBattleS8ChampionWinLoseGroupView_ui:onClickRecordBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecordBtn", pSender, event)
end

function DragonBattleS8ChampionWinLoseGroupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.DragonBattleS8ChampionWinLoseGroupCell", 1, 16, "DragonBattleS8ChampionWinLoseGroupCell")
	TableViewSmoker:createView(self, "m_listTableView1", "game.dragonBattle.S8.DragonBattleS8ChampionWinLoseGroupCell", 1, 8, "DragonBattleS8ChampionWinLoseGroupCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.dragonBattle.S8.DragonBattleS8ChampionWinLoseGroupCell", 1, 8, "DragonBattleS8ChampionWinLoseGroupCell")
end

function DragonBattleS8ChampionWinLoseGroupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8ChampionWinLoseGroupView_ui

