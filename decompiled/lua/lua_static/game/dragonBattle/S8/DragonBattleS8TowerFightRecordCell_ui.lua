----------------------------
-- Author: Elex
-- Date: 2020-11-19 Thursday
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
local DragonBattleS8TowerFightRecordCell_ui = class("DragonBattleS8TowerFightRecordCell_ui")

--#ui propertys


--#function
function DragonBattleS8TowerFightRecordCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8TowerFightRecordCell_ui.new()
	CustomUtility:LoadUi("DragonBattleS8TowerFightRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8TowerFightRecordCell_ui:initLang()
end

function DragonBattleS8TowerFightRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8TowerFightRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS8TowerFightRecordCell_ui

