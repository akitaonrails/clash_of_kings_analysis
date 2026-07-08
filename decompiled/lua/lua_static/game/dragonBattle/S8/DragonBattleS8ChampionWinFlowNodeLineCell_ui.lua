----------------------------
-- Author: Elex
-- Date: 2023-11-13 Monday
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
local DragonBattleS8ChampionWinFlowNodeLineCell_ui = class("DragonBattleS8ChampionWinFlowNodeLineCell_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionWinFlowNodeLineCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionWinFlowNodeLineCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionWinFlowNodeLineCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ChampionWinFlowNodeLineCell_ui:initLang()
end

function DragonBattleS8ChampionWinFlowNodeLineCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionWinFlowNodeLineCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS8ChampionWinFlowNodeLineCell_ui

