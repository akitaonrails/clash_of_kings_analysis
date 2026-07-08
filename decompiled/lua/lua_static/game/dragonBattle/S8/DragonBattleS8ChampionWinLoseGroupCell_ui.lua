----------------------------
-- Author: Elex
-- Date: 2020-11-27 Friday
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
local DragonBattleS8ChampionWinLoseGroupCell_ui = class("DragonBattleS8ChampionWinLoseGroupCell_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionWinLoseGroupCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionWinLoseGroupCell_ui.new()
	CustomUtility:LoadUi("DragonBattleS8ChampionWinLoseGroupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ChampionWinLoseGroupCell_ui:initLang()
end

function DragonBattleS8ChampionWinLoseGroupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionWinLoseGroupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS8ChampionWinLoseGroupCell_ui

