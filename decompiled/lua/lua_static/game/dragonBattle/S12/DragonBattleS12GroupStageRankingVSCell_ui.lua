----------------------------
-- Author: Elex
-- Date: 2024-12-12 Thursday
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
local DragonBattleS12GroupStageRankingVSCell_ui = class("DragonBattleS12GroupStageRankingVSCell_ui")

--#ui propertys


--#function
function DragonBattleS12GroupStageRankingVSCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS12GroupStageRankingVSCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS12GroupStageRankingVSCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS12GroupStageRankingVSCell_ui:initLang()
end

function DragonBattleS12GroupStageRankingVSCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS12GroupStageRankingVSCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS12GroupStageRankingVSCell_ui

