----------------------------
-- Author: Elex
-- Date: 2020-07-10 Friday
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
local BuildGatherNode_ui = class("BuildGatherNode_ui")

--#ui propertys


--#function
function BuildGatherNode_ui:create(owner, viewType, paramTable)
	local ret = BuildGatherNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftBuildGatherNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuildGatherNode_ui:initLang()
	LabelSmoker:setText(self.m_tipText, "45000775")
end

function BuildGatherNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuildGatherNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BuildGatherNode_ui

