----------------------------
-- Author: Elex
-- Date: 2019-06-06 Thursday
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
local DragonBattleObMvpCmpView_ui = class("DragonBattleObMvpCmpView_ui")

--#ui propertys


--#function
function DragonBattleObMvpCmpView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleObMvpCmpView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleObMvpCmpView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleObMvpCmpView_ui:initLang()
end

function DragonBattleObMvpCmpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleObMvpCmpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleObMvpCmpView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.dragonBattle.DragonBattleObMvpCmpCell", 1, 2, "DragonBattleObMvpCmpCell")
end

function DragonBattleObMvpCmpView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleObMvpCmpView_ui

