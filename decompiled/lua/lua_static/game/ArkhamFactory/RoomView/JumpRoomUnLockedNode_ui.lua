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
local JumpRoomUnLockedNode_ui = class("JumpRoomUnLockedNode_ui")

--#ui propertys


--#function
function JumpRoomUnLockedNode_ui:create(owner, viewType, paramTable)
	local ret = JumpRoomUnLockedNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("JumpRoomUnLockedNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function JumpRoomUnLockedNode_ui:initLang()
end

function JumpRoomUnLockedNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function JumpRoomUnLockedNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function JumpRoomUnLockedNode_ui:onLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLock", pSender, event)
end

return JumpRoomUnLockedNode_ui

