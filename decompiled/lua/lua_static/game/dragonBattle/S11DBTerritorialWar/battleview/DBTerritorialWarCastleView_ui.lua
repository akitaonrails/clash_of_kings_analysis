----------------------------
-- Author: Elex
-- Date: 2025-10-22 Wednesday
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
local DBTerritorialWarCastleView_ui = class("DBTerritorialWarCastleView_ui")

--#ui propertys


--#function
function DBTerritorialWarCastleView_ui:create(owner, viewType, paramTable)
	local ret = DBTerritorialWarCastleView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DBTerritorialWarCastleView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DBTerritorialWarCastleView_ui:initLang()
	LabelSmoker:setText(self.m_ndesLog, "138130")
	LabelSmoker:setText(self.m_lbCarDesc1, "53139872")
	ButtonSmoker:setText(self.m_buildingLogBtn, "110110")
end

function DBTerritorialWarCastleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTerritorialWarCastleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTerritorialWarCastleView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function DBTerritorialWarCastleView_ui:onFuncClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFuncClick", pSender, event)
end

function DBTerritorialWarCastleView_ui:onBuildingLogClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuildingLogClick", pSender, event)
end

function DBTerritorialWarCastleView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.dragonBattle.S11DBTerritorialWar.battleview.log.DBOBBuildingLogCell", 1, 5, "DBOBBuildingLogCell")
end

function DBTerritorialWarCastleView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DBTerritorialWarCastleView_ui

