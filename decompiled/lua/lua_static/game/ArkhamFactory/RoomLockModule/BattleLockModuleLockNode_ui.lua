----------------------------
-- Author: Elex
-- Date: 2024-02-01 Thursday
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
local BattleLockModuleLockNode_ui = class("BattleLockModuleLockNode_ui")

--#ui propertys


--#function
function BattleLockModuleLockNode_ui:create(owner, viewType, paramTable)
	local ret = BattleLockModuleLockNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattleLockModuleLockNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleLockModuleLockNode_ui:initLang()
end

function BattleLockModuleLockNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleLockModuleLockNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleLockModuleLockNode_ui:onLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLock", pSender, event)
end

return BattleLockModuleLockNode_ui

