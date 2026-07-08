----------------------------
-- Author: Elex
-- Date: 2025-07-02 Wednesday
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
local LongPressTipNode_ui = class("LongPressTipNode_ui")

--#ui propertys


--#function
function LongPressTipNode_ui:create(owner, viewType, paramTable)
	local ret = LongPressTipNode_ui.new()
	CustomUtility:LoadUi("LongPressTipNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LongPressTipNode_ui:initLang()
	LabelSmoker:setText(self.m_lbTip, "53109801")
end

function LongPressTipNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LongPressTipNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LongPressTipNode_ui

