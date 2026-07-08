----------------------------
-- Author: Elex
-- Date: 2021-08-16 Monday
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
local ConferenceTournamentRewardCell_ui = class("ConferenceTournamentRewardCell_ui")

--#ui propertys


--#function
function ConferenceTournamentRewardCell_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentRewardCell_ui.new()
	CustomUtility:LoadUi("ConferenceTournamentRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ConferenceTournamentRewardCell_ui:initLang()
end

function ConferenceTournamentRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConferenceTournamentRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.dragonTower.DragonTowerRewardIcon", 0, 9, "RaceRewardIcon")
end

function ConferenceTournamentRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ConferenceTournamentRewardCell_ui

