----------------------------
-- Author: Elex
-- Date: 2024-10-24 Thursday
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
local DragonBattleS12GroupStageRankingNode_ui = class("DragonBattleS12GroupStageRankingNode_ui")

--#ui propertys


--#function
function DragonBattleS12GroupStageRankingNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS12GroupStageRankingNode_ui.new()
	CustomUtility:LoadUi("DragonBattleS12GroupStageRankingNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS12GroupStageRankingNode_ui:initLang()
end

function DragonBattleS12GroupStageRankingNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS12GroupStageRankingNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS12GroupStageRankingNode_ui

