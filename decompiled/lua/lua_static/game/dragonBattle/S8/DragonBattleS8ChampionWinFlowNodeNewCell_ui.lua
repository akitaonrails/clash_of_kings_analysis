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
local DragonBattleS8ChampionWinFlowNodeNewCell_ui = class("DragonBattleS8ChampionWinFlowNodeNewCell_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionWinFlowNodeNewCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionWinFlowNodeNewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionWinFlowNodeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ChampionWinFlowNodeNewCell_ui:initLang()
end

function DragonBattleS8ChampionWinFlowNodeNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionWinFlowNodeNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS8ChampionWinFlowNodeNewCell_ui

