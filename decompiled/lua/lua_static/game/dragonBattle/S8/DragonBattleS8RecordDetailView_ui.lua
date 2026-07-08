----------------------------
-- Author: Elex
-- Date: 2020-09-28 Monday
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
local DragonBattleS8RecordDetailView_ui = class("DragonBattleS8RecordDetailView_ui")

--#ui propertys


--#function
function DragonBattleS8RecordDetailView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8RecordDetailView_ui.new()
	CustomUtility:LoadUi("DragonBattleS8RecordDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8RecordDetailView_ui:initLang()
	LabelSmoker:setText(self.m_lblVs1, "10200423")
end

function DragonBattleS8RecordDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8RecordDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8RecordDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.DragonBattleS8RecordDetailCell", 1, 5, "DragonBattleS8RecordDetailCell")
end

function DragonBattleS8RecordDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8RecordDetailView_ui

