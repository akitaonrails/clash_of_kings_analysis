----------------------------
-- Author: Elex
-- Date: 2020-07-21 Tuesday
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
local MatchProgressNode_ui = class("MatchProgressNode_ui")

--#ui propertys


--#function
function MatchProgressNode_ui:create(owner, viewType, paramTable)
	local ret = MatchProgressNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftProgressNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MatchProgressNode_ui:initLang()
	LabelSmoker:setText(self.m_curStage1Text, "45000253")
	LabelSmoker:setText(self.m_curStage2Text, "45000254")
	LabelSmoker:setText(self.m_curStage3Text, "45000255")
end

function MatchProgressNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MatchProgressNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MatchProgressNode_ui

