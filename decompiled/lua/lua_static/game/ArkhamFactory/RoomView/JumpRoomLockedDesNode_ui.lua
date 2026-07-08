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
local JumpRoomLockedDesNode_ui = class("JumpRoomLockedDesNode_ui")

--#ui propertys


--#function
function JumpRoomLockedDesNode_ui:create(owner, viewType, paramTable)
	local ret = JumpRoomLockedDesNode_ui.new()
	CustomUtility:LoadUi("JumpRoomLockedDesNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function JumpRoomLockedDesNode_ui:initLang()
end

function JumpRoomLockedDesNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function JumpRoomLockedDesNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return JumpRoomLockedDesNode_ui

