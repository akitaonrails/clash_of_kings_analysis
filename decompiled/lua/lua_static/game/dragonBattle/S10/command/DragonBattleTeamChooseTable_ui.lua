----------------------------
-- Author: Elex
-- Date: 2022-11-20 Sunday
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
local DragonBattleTeamChooseTable_ui = class("DragonBattleTeamChooseTable_ui")

--#ui propertys


--#function
function DragonBattleTeamChooseTable_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleTeamChooseTable_ui.new()
	CustomUtility:LoadUi("DragonBattleTeamChooseTable.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleTeamChooseTable_ui:initLang()
end

function DragonBattleTeamChooseTable_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleTeamChooseTable_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleTeamChooseTable_ui:onControlButton88(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton88", pSender, event)
end

function DragonBattleTeamChooseTable_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.dragonBattle.S10.command.DragonBattleTeamChooseNode", 0, 10, "DragonBattleTeamChooseNode")
end

function DragonBattleTeamChooseTable_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleTeamChooseTable_ui

