----------------------------
-- Author: Elex
-- Date: 2019-09-26 Thursday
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
local QueenWorldCupTeamDetailView_ui = class("QueenWorldCupTeamDetailView_ui")

--#ui propertys


--#function
function QueenWorldCupTeamDetailView_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupTeamDetailView_ui.new()
	CustomUtility:LoadUi("QueenWorldCupTeamDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QueenWorldCupTeamDetailView_ui:initLang()
end

function QueenWorldCupTeamDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupTeamDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupTeamDetailView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function QueenWorldCupTeamDetailView_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

function QueenWorldCupTeamDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.QueenWorldCup.QueenWorldCupTeamDetailCell", 1, 20, "QueenWorldCupTeamDetailCell")
end

function QueenWorldCupTeamDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QueenWorldCupTeamDetailView_ui

