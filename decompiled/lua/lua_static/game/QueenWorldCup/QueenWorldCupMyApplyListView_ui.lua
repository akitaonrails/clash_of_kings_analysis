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
local QueenWorldCupMyApplyListView_ui = class("QueenWorldCupMyApplyListView_ui")

--#ui propertys


--#function
function QueenWorldCupMyApplyListView_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupMyApplyListView_ui.new()
	CustomUtility:LoadUi("QueenWorldCupMyApplyListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QueenWorldCupMyApplyListView_ui:initLang()
end

function QueenWorldCupMyApplyListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupMyApplyListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupMyApplyListView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function QueenWorldCupMyApplyListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.QueenWorldCup.QueenWorldCupJoinTeamCell", 1, 0, "QueenWorldCupJoinTeamCell")
end

function QueenWorldCupMyApplyListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QueenWorldCupMyApplyListView_ui

