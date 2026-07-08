----------------------------
-- Author: Elex
-- Date: 2024-10-29 Tuesday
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
local DragonBattleS11ChampionGroupView_ui = class("DragonBattleS11ChampionGroupView_ui")

--#ui propertys


--#function
function DragonBattleS11ChampionGroupView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11ChampionGroupView_ui.new()
	CustomUtility:LoadUi("DragonBattleS11ChampionGroupView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS11ChampionGroupView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitleKingdom, "52248370")
	LabelSmoker:setText(self.m_lbTitleAbbr, "52248371")
	MarqueeSmoker:setText(self.m_lbTitleRank, "52665920")
end

function DragonBattleS11ChampionGroupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11ChampionGroupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11ChampionGroupView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS11ChampionGroupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S11.DragonBattleS11ChampionGroupCell", 1, 5, "DragonBattleS11ChampionGroupCell")
end

function DragonBattleS11ChampionGroupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS11ChampionGroupView_ui

