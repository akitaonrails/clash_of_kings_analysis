----------------------------
-- Author: Elex
-- Date: 2020-03-16 Monday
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
local FightDeathVoteListView_ui = class("FightDeathVoteListView_ui")

--#ui propertys


--#function
function FightDeathVoteListView_ui:create(owner, viewType, paramTable)
	local ret = FightDeathVoteListView_ui.new()
	CustomUtility:LoadUi("FightDeathVoteListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FightDeathVoteListView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9900350")
	ButtonSmoker:setText(self.m_btnOk, "101274")
end

function FightDeathVoteListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FightDeathVoteListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FightDeathVoteListView_ui:onClickBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOk", pSender, event)
end

function FightDeathVoteListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.fightDeath.FightDeathVoteListCell", 1, 5, "FightDeathVoteListCell")
end

function FightDeathVoteListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FightDeathVoteListView_ui

