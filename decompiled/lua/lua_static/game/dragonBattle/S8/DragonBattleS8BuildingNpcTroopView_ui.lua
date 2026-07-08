----------------------------
-- Author: Elex
-- Date: 2020-10-21 Wednesday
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
local DragonBattleS8BuildingNpcTroopView_ui = class("DragonBattleS8BuildingNpcTroopView_ui")

--#ui propertys


--#function
function DragonBattleS8BuildingNpcTroopView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8BuildingNpcTroopView_ui.new()
	CustomUtility:LoadUi("DragonBattleS8BuildingNpcTroopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8BuildingNpcTroopView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
	LabelSmoker:setText(self.m_tagLabel, "9711733")
	LabelSmoker:setText(self.m_lblKillPoints, "9711733")
	LabelSmoker:setText(self.m_allLabel, "9711734")
	ButtonSmoker:setText(self.m_btnTroop, "9711731")
	ButtonSmoker:setText(self.m_btnExpla, "108730")
end

function DragonBattleS8BuildingNpcTroopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8BuildingNpcTroopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8BuildingNpcTroopView_ui:onClickTroop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroop", pSender, event)
end

function DragonBattleS8BuildingNpcTroopView_ui:onClickExpla(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExpla", pSender, event)
end

return DragonBattleS8BuildingNpcTroopView_ui

