----------------------------
-- Author: Elex
-- Date: 2023-10-23 Monday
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
local DragonBattleEmployCell_ui = class("DragonBattleEmployCell_ui")

--#ui propertys


--#function
function DragonBattleEmployCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleEmployCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleEmployCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleEmployCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnFight, "140049")
	ButtonSmoker:setText(self.m_btnUnFight, "140050")
end

function DragonBattleEmployCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleEmployCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleEmployCell_ui:onClickUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlock", pSender, event)
end

function DragonBattleEmployCell_ui:onClickInvite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvite", pSender, event)
end

function DragonBattleEmployCell_ui:onClickFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFight", pSender, event)
end

function DragonBattleEmployCell_ui:onClickUnFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnFight", pSender, event)
end

function DragonBattleEmployCell_ui:onClickClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClick", pSender, event)
end

return DragonBattleEmployCell_ui

