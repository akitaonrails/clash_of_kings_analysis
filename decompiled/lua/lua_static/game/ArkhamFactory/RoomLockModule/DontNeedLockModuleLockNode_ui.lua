----------------------------
-- Author: Elex
-- Date: 2024-01-30 Tuesday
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
local DontNeedLockModuleLockNode_ui = class("DontNeedLockModuleLockNode_ui")

--#ui propertys


--#function
function DontNeedLockModuleLockNode_ui:create(owner, viewType, paramTable)
	local ret = DontNeedLockModuleLockNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DontNeedLockModuleLockNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DontNeedLockModuleLockNode_ui:initLang()
end

function DontNeedLockModuleLockNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DontNeedLockModuleLockNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DontNeedLockModuleLockNode_ui:onLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLock", pSender, event)
end

return DontNeedLockModuleLockNode_ui

