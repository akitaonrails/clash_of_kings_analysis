----------------------------
-- Author: Elex
-- Date: 2023-03-15 Wednesday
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
local DBTerritorialWarScoreView_ui = class("DBTerritorialWarScoreView_ui")

--#ui propertys


--#function
function DBTerritorialWarScoreView_ui:create(owner, viewType, paramTable)
	local ret = DBTerritorialWarScoreView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarScoreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DBTerritorialWarScoreView_ui:initLang()
end

function DBTerritorialWarScoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTerritorialWarScoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTerritorialWarScoreView_ui:swtich1(pSender, event)
	ButtonSmoker:forwardFunction(self, "swtich1", pSender, event)
end

function DBTerritorialWarScoreView_ui:swtich2(pSender, event)
	ButtonSmoker:forwardFunction(self, "swtich2", pSender, event)
end

function DBTerritorialWarScoreView_ui:swtich3(pSender, event)
	ButtonSmoker:forwardFunction(self, "swtich3", pSender, event)
end

function DBTerritorialWarScoreView_ui:leaveBattleGround(pSender, event)
	ButtonSmoker:forwardFunction(self, "leaveBattleGround", pSender, event)
end

function DBTerritorialWarScoreView_ui:onShowHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowHelp", pSender, event)
end

function DBTerritorialWarScoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.dragonBattle.S11DBTerritorialWar.battleview.score.DBTerritorialWarScoreCell", 1, 10, "TerritorialWarScoreCell")
end

function DBTerritorialWarScoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DBTerritorialWarScoreView_ui

