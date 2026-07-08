----------------------------
-- Author: Elex
-- Date: 2026-03-10 Tuesday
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
local BuildingUnlockFeatureCell_ui = class("BuildingUnlockFeatureCell_ui")

--#ui propertys


--#function
function BuildingUnlockFeatureCell_ui:create(owner, viewType, paramTable)
	local ret = BuildingUnlockFeatureCell_ui.new()
	CustomUtility:DoRes(777, true)
	CustomUtility:LoadUi("BuildingUnlockFeatureCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuildingUnlockFeatureCell_ui:initLang()
end

function BuildingUnlockFeatureCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuildingUnlockFeatureCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BuildingUnlockFeatureCell_ui

