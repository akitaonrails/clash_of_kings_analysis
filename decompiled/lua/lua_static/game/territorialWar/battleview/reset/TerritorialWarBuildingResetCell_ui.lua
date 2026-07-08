----------------------------
-- Author: Elex
-- Date: 2023-03-02 Thursday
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
local TerritorialWarBuildingResetCell_ui = class("TerritorialWarBuildingResetCell_ui")

--#ui propertys


--#function
function TerritorialWarBuildingResetCell_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarBuildingResetCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarBuildingResetCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritorialWarBuildingResetCell_ui:initLang()
end

function TerritorialWarBuildingResetCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarBuildingResetCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritorialWarBuildingResetCell_ui:onResetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResetClick", pSender, event)
end

return TerritorialWarBuildingResetCell_ui

