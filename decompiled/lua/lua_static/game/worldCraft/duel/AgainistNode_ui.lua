----------------------------
-- Author: Elex
-- Date: 2020-06-23 Tuesday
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
local AgainistNode_ui = class("AgainistNode_ui")

--#ui propertys


--#function
function AgainistNode_ui:create(owner, viewType, paramTable)
	local ret = AgainistNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftDuelAgainistNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AgainistNode_ui:initLang()
	LabelSmoker:setText(self.m_text1, "45000224")
	LabelSmoker:setText(self.m_text2, "45000224")
end

function AgainistNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AgainistNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AgainistNode_ui

