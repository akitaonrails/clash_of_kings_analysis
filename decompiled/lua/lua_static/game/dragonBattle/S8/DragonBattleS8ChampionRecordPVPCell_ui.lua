----------------------------
-- Author: Elex
-- Date: 2021-11-12 Friday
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
local DragonBattleS8ChampionRecordPVPCell_ui = class("DragonBattleS8ChampionRecordPVPCell_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionRecordPVPCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionRecordPVPCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionRecordPVPCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8ChampionRecordPVPCell_ui:initLang()
end

function DragonBattleS8ChampionRecordPVPCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionRecordPVPCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ChampionRecordPVPCell_ui:onLiveClickRed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLiveClickRed", pSender, event)
end

return DragonBattleS8ChampionRecordPVPCell_ui

