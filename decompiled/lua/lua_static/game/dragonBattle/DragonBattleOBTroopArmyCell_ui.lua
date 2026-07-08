----------------------------
-- Author: Elex
-- Date: 2020-02-11 Tuesday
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
local DragonBattleOBTroopArmyCell_ui = class("DragonBattleOBTroopArmyCell_ui")

--#ui propertys


--#function
function DragonBattleOBTroopArmyCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleOBTroopArmyCell_ui.new()
	CustomUtility:LoadUi("DragonBattleOBTroopArmyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleOBTroopArmyCell_ui:initLang()
end

function DragonBattleOBTroopArmyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleOBTroopArmyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleOBTroopArmyCell_ui

