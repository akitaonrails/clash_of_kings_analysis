----------------------------
-- Author: Elex
-- Date: 2019-03-07 Thursday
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
local VoidBattlefieldTroopArmyCell_ui = class("VoidBattlefieldTroopArmyCell_ui")

--#ui propertys


--#function
function VoidBattlefieldTroopArmyCell_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldTroopArmyCell_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldTroopArmyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldTroopArmyCell_ui:initLang()
end

function VoidBattlefieldTroopArmyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldTroopArmyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return VoidBattlefieldTroopArmyCell_ui

