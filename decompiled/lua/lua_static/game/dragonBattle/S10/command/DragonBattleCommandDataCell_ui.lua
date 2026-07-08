----------------------------
-- Author: Elex
-- Date: 2023-01-16 Monday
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
local DragonBattleCommandDataCell_ui = class("DragonBattleCommandDataCell_ui")

--#ui propertys


--#function
function DragonBattleCommandDataCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleCommandDataCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("DragonBattleCommandDataCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleCommandDataCell_ui:initLang()
end

function DragonBattleCommandDataCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleCommandDataCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleCommandDataCell_ui:onClickPos(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPos", pSender, event)
end

return DragonBattleCommandDataCell_ui

