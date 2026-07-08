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
local RoomBaseInfoNode_ui = class("RoomBaseInfoNode_ui")

--#ui propertys


--#function
function RoomBaseInfoNode_ui:create(owner, viewType, paramTable)
	local ret = RoomBaseInfoNode_ui.new()
	CustomUtility:LoadUi("RoomBaseInfoNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomBaseInfoNode_ui:initLang()
end

function RoomBaseInfoNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomBaseInfoNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RoomBaseInfoNode_ui

