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
local DragonBattleCommandMarkNode_ui = class("DragonBattleCommandMarkNode_ui")

--#ui propertys


--#function
function DragonBattleCommandMarkNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleCommandMarkNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleCommandMarkNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleCommandMarkNode_ui:initLang()
end

function DragonBattleCommandMarkNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleCommandMarkNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleCommandMarkNode_ui

