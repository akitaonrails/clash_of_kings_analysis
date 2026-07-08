----------------------------
-- Author: Elex
-- Date: 2019-04-28 Sunday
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
local DragonBattleDataComparisonCell_ui = class("DragonBattleDataComparisonCell_ui")

--#ui propertys


--#function
function DragonBattleDataComparisonCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleDataComparisonCell_ui.new()
	CustomUtility:LoadUi("DragonBattleDataComparisonCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleDataComparisonCell_ui:initLang()
end

function DragonBattleDataComparisonCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleDataComparisonCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleDataComparisonCell_ui

