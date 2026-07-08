----------------------------
-- Author: Elex
-- Date: 2020-11-03 Tuesday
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
local DragonBattleS8MatchDetailView_ui = class("DragonBattleS8MatchDetailView_ui")

--#ui propertys


--#function
function DragonBattleS8MatchDetailView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8MatchDetailView_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8MatchDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8MatchDetailView_ui:initLang()
end

function DragonBattleS8MatchDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8MatchDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8MatchDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.DragonBattleS8MatchDetailCell", 1, 5, "DragonBattleS8MatchDetailCell")
end

function DragonBattleS8MatchDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8MatchDetailView_ui

