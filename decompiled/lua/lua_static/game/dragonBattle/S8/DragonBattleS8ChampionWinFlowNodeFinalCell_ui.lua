----------------------------
-- Author: Elex
-- Date: 2023-11-10 Friday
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
local DragonBattleS8ChampionWinFlowNodeFinalCell_ui = class("DragonBattleS8ChampionWinFlowNodeFinalCell_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionWinFlowNodeFinalCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionWinFlowNodeFinalCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionWinFlowNodeFinalCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ChampionWinFlowNodeFinalCell_ui:initLang()
end

function DragonBattleS8ChampionWinFlowNodeFinalCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionWinFlowNodeFinalCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS8ChampionWinFlowNodeFinalCell_ui

