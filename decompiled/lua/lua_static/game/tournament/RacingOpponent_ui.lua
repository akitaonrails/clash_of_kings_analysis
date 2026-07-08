----------------------------
-- Author: Elex
-- Date: 2021-03-10 Wednesday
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
local RacingOpponent_ui = class("RacingOpponent_ui")

--#ui propertys


--#function
function RacingOpponent_ui:create(owner, viewType, paramTable)
	local ret = RacingOpponent_ui.new()
	CustomUtility:LoadUi("RacingOpponent.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RacingOpponent_ui:initLang()
end

function RacingOpponent_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingOpponent_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingOpponent_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function RacingOpponent_ui:onRefreshClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefreshClick", pSender, event)
end

function RacingOpponent_ui:onClickEffectDes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEffectDes", pSender, event)
end

function RacingOpponent_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.tournament.RacingOpponentCell", 1, 2, "RacingPersonInfoCell")
end

function RacingOpponent_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RacingOpponent_ui

