----------------------------
-- Author: Elex
-- Date: 2023-10-08 Sunday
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
local DBTerritorialWarBuildingResetView_ui = class("DBTerritorialWarBuildingResetView_ui")

--#ui propertys


--#function
function DBTerritorialWarBuildingResetView_ui:create(owner, viewType, paramTable)
	local ret = DBTerritorialWarBuildingResetView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DBTerritorialWarBuildingResetView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DBTerritorialWarBuildingResetView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52525340")
end

function DBTerritorialWarBuildingResetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTerritorialWarBuildingResetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTerritorialWarBuildingResetView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DBTerritorialWarBuildingResetView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.dragonBattle.S11DBTerritorialWar.battleview.reset.DBTerritorialWarBuildingResetCell", 1, 5, "DBTerritorialWarBuildingResetCell")
end

function DBTerritorialWarBuildingResetView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DBTerritorialWarBuildingResetView_ui

