----------------------------
-- Author: Elex
-- Date: 2021-08-13 Friday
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
local ConferenceTournamentSoldierView_ui = class("ConferenceTournamentSoldierView_ui")

--#ui propertys


--#function
function ConferenceTournamentSoldierView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentSoldierView_ui.new()
	CustomUtility:LoadUi("ConferenceTournamentSoldierView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ConferenceTournamentSoldierView_ui:initLang()
	LabelSmoker:setText(self.m_tagLabel, "169015")
end

function ConferenceTournamentSoldierView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentSoldierView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConferenceTournamentSoldierView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelSoldierInfoCell", 1, 5, "AllianceDuelSoldierInfoCell")
end

function ConferenceTournamentSoldierView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ConferenceTournamentSoldierView_ui

