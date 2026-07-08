----------------------------
-- Author: Elex
-- Date: 2020-12-07 Monday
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
local DragonBattleS8ChampionWinFlowNode_ui = class("DragonBattleS8ChampionWinFlowNode_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionWinFlowNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionWinFlowNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionWinFlowNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ChampionWinFlowNode_ui:initLang()
end

function DragonBattleS8ChampionWinFlowNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionWinFlowNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS8ChampionWinFlowNode_ui

