----------------------------
-- Author: Elex
-- Date: 2026-06-02 Tuesday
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
local GreenMileStoneUnlockNode_ui = class("GreenMileStoneUnlockNode_ui")

--#ui propertys


--#function
function GreenMileStoneUnlockNode_ui:create(owner, viewType, paramTable)
	local ret = GreenMileStoneUnlockNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenMileStoneUnlockNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenMileStoneUnlockNode_ui:initLang()
	LabelSmoker:setText(self.m_label, "102113")
end

function GreenMileStoneUnlockNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenMileStoneUnlockNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GreenMileStoneUnlockNode_ui

