----------------------------
-- Author: Elex
-- Date: 2020-06-03 Wednesday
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
local TeamInvitePlayerListView_ui = class("TeamInvitePlayerListView_ui")

--#ui propertys


--#function
function TeamInvitePlayerListView_ui:create(owner, viewType, paramTable)
	local ret = TeamInvitePlayerListView_ui.new()
	CustomUtility:LoadUi("KnightTeamInvitePlayerListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TeamInvitePlayerListView_ui:initLang()
end

function TeamInvitePlayerListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TeamInvitePlayerListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TeamInvitePlayerListView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function TeamInvitePlayerListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.knightActivity.teamBattle.KnightTeamInviteTitleCell", 1, 5, "KnightTeamInviteTitleCell")
end

function TeamInvitePlayerListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TeamInvitePlayerListView_ui

