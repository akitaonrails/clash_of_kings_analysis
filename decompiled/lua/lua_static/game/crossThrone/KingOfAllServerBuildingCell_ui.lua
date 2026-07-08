----------------------------
-- Author: Elex
-- Date: 2018-11-01 Thursday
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
local KingOfAllServerBuildingCell_ui = class("KingOfAllServerBuildingCell_ui")

--#ui propertys


--#function
function KingOfAllServerBuildingCell_ui:create(owner, viewType, paramTable)
	local ret = KingOfAllServerBuildingCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("KingOfAllServerBuildingCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingOfAllServerBuildingCell_ui:initLang()
end

function KingOfAllServerBuildingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingOfAllServerBuildingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingOfAllServerBuildingCell_ui

