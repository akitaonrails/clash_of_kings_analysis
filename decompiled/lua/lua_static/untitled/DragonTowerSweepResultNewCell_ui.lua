----------------------------
-- Author: Elex
-- Date: 2022-10-12 Wednesday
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
local DragonTowerSweepResultNewCell_ui = class("DragonTowerSweepResultNewCell_ui")

--#ui propertys


--#function
function DragonTowerSweepResultNewCell_ui:create(owner, viewType, paramTable)
	local ret = DragonTowerSweepResultNewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonTowerSweepResultNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonTowerSweepResultNewCell_ui:initLang()
end

function DragonTowerSweepResultNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTowerSweepResultNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonTowerSweepResultNewCell_ui

