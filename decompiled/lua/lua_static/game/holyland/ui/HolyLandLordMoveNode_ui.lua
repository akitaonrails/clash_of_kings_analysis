----------------------------
-- Author: Elex
-- Date: 2025-09-02 Tuesday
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
local HolyLandLordMoveNode_ui = class("HolyLandLordMoveNode_ui")

--#ui propertys


--#function
function HolyLandLordMoveNode_ui:create(owner, viewType, paramTable)
	local ret = HolyLandLordMoveNode_ui.new()
	CustomUtility:LoadUi("HolyLandLordMoveNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandLordMoveNode_ui:initLang()
end

function HolyLandLordMoveNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandLordMoveNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandLordMoveNode_ui

