----------------------------
-- Author: Elex
-- Date: 2024-10-21 Monday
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
local ForeignCiviTechTreeNode_ui = class("ForeignCiviTechTreeNode_ui")

--#ui propertys


--#function
function ForeignCiviTechTreeNode_ui:create(owner, viewType, paramTable)
	local ret = ForeignCiviTechTreeNode_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ForeignCiviTechTreeNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ForeignCiviTechTreeNode_ui:initLang()
end

function ForeignCiviTechTreeNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ForeignCiviTechTreeNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ForeignCiviTechTreeNode_ui

