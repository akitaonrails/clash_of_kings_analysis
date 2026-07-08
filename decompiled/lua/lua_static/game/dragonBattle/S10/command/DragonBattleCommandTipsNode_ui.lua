----------------------------
-- Author: Elex
-- Date: 2022-11-25 Friday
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
local DragonBattleCommandTipsNode_ui = class("DragonBattleCommandTipsNode_ui")

--#ui propertys


--#function
function DragonBattleCommandTipsNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleCommandTipsNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleCommandTipsNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleCommandTipsNode_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle, "140361")
end

function DragonBattleCommandTipsNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleCommandTipsNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleCommandTipsNode_ui

