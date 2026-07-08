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
local DBTerritorialWarBuildingResetCell_ui = class("DBTerritorialWarBuildingResetCell_ui")

--#ui propertys


--#function
function DBTerritorialWarBuildingResetCell_ui:create(owner, viewType, paramTable)
	local ret = DBTerritorialWarBuildingResetCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DBTerritorialWarBuildingResetCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBTerritorialWarBuildingResetCell_ui:initLang()
end

function DBTerritorialWarBuildingResetCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBTerritorialWarBuildingResetCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DBTerritorialWarBuildingResetCell_ui:onResetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResetClick", pSender, event)
end

return DBTerritorialWarBuildingResetCell_ui

