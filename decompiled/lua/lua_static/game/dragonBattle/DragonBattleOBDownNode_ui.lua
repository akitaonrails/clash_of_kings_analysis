----------------------------
-- Author: Elex
-- Date: 2019-04-29 Monday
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
local DragonBattleOBDownNode_ui = class("DragonBattleOBDownNode_ui")

--#ui propertys


--#function
function DragonBattleOBDownNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleOBDownNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleOBDownNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleOBDownNode_ui:initLang()
end

function DragonBattleOBDownNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleOBDownNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleOBDownNode_ui:onControlButton38(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton38", pSender, event)
end

function DragonBattleOBDownNode_ui:onClickRed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRed", pSender, event)
end

function DragonBattleOBDownNode_ui:onClickReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReport", pSender, event)
end

function DragonBattleOBDownNode_ui:onClickBlue(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlue", pSender, event)
end

return DragonBattleOBDownNode_ui

