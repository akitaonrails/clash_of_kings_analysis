----------------------------
-- Author: Elex
-- Date: 2020-10-21 Wednesday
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
local DragonBattleS8TowerFightRecordView_ui = class("DragonBattleS8TowerFightRecordView_ui")

--#ui propertys


--#function
function DragonBattleS8TowerFightRecordView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8TowerFightRecordView_ui.new()
	CustomUtility:LoadUi("DragonBattleS8TowerFightRecordView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8TowerFightRecordView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "164248")
end

function DragonBattleS8TowerFightRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8TowerFightRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8TowerFightRecordView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS8TowerFightRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.DragonBattleS8TowerFightRecordCell", 1, 5, "DragonBattleS8TowerFightRecordCell")
end

function DragonBattleS8TowerFightRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8TowerFightRecordView_ui

