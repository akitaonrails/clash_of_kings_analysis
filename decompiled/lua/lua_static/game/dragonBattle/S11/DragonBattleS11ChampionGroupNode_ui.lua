----------------------------
-- Author: Elex
-- Date: 2023-10-25 Wednesday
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
local DragonBattleS11ChampionGroupNode_ui = class("DragonBattleS11ChampionGroupNode_ui")

--#ui propertys


--#function
function DragonBattleS11ChampionGroupNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11ChampionGroupNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11ChampionGroupNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS11ChampionGroupNode_ui:initLang()
	LabelSmoker:setText(self.m_addLabel2, "52525566")
end

function DragonBattleS11ChampionGroupNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11ChampionGroupNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11ChampionGroupNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.dragonBattle.S11.DragonBattleS11ChampionGroupNodeCell", 1, 4, "DragonBattleS11ChampionGroupNodeCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.dragonBattle.S11.DragonBattleS11ChampionGroupNodeCell", 1, 4, "DragonBattleS11ChampionGroupNodeCell")
end

function DragonBattleS11ChampionGroupNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS11ChampionGroupNode_ui

