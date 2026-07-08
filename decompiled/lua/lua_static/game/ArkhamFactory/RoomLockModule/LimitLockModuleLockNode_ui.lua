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
local LimitLockModuleLockNode_ui = class("LimitLockModuleLockNode_ui")

--#ui propertys


--#function
function LimitLockModuleLockNode_ui:create(owner, viewType, paramTable)
	local ret = LimitLockModuleLockNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("LimitLockModuleLockNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LimitLockModuleLockNode_ui:initLang()
end

function LimitLockModuleLockNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LimitLockModuleLockNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LimitLockModuleLockNode_ui:onLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLock", pSender, event)
end

return LimitLockModuleLockNode_ui

