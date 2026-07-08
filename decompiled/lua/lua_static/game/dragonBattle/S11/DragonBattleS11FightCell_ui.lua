----------------------------
-- Author: Elex
-- Date: 2023-11-06 Monday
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
local DragonBattleS11FightCell_ui = class("DragonBattleS11FightCell_ui")

--#ui propertys


--#function
function DragonBattleS11FightCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11FightCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11FightCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11FightCell_ui:initLang()
	LabelSmoker:setText(self.m_kingdomRight, "52525570")
end

function DragonBattleS11FightCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11FightCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11FightCell_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function DragonBattleS11FightCell_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function DragonBattleS11FightCell_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return DragonBattleS11FightCell_ui

