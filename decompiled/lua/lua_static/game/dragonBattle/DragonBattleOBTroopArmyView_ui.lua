----------------------------
-- Author: Elex
-- Date: 2020-02-14 Friday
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
local DragonBattleOBTroopArmyView_ui = class("DragonBattleOBTroopArmyView_ui")

--#ui propertys


--#function
function DragonBattleOBTroopArmyView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleOBTroopArmyView_ui.new()
	CustomUtility:LoadUi("DragonBattleOBTroopArmyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleOBTroopArmyView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "108585")
	LabelSmoker:setText(self.m_tipNoTroops, "140174")
end

function DragonBattleOBTroopArmyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleOBTroopArmyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleOBTroopArmyView_ui

