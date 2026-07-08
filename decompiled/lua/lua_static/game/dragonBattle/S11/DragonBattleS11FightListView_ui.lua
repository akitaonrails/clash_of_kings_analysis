----------------------------
-- Author: Elex
-- Date: 2023-11-03 Friday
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
local DragonBattleS11FightListView_ui = class("DragonBattleS11FightListView_ui")

--#ui propertys


--#function
function DragonBattleS11FightListView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11FightListView_ui.new()
	CustomUtility:LoadUi("DragonBattleS11FightListView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS11FightListView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52525564")
	LabelSmoker:setText(self.m_lbTip, "149254")
end

function DragonBattleS11FightListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11FightListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11FightListView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS11FightListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S11.DragonBattleS11FightCell", 1, 5, "DragonBattleS11FightCell")
end

function DragonBattleS11FightListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS11FightListView_ui

