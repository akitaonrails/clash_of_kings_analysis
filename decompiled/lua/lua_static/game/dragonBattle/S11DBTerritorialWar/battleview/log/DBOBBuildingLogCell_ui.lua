----------------------------
-- Author: Elex
-- Date: 2023-10-07 Saturday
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
local DBOBBuildingLogCell_ui = class("DBOBBuildingLogCell_ui")

--#ui propertys


--#function
function DBOBBuildingLogCell_ui:create(owner, viewType, paramTable)
	local ret = DBOBBuildingLogCell_ui.new()
	CustomUtility:LoadUi("DBOBBuildingLogCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DBOBBuildingLogCell_ui:initLang()
end

function DBOBBuildingLogCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DBOBBuildingLogCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DBOBBuildingLogCell_ui

