----------------------------
-- Author: Elex
-- Date: 2021-08-25 Wednesday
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
local ExtensionPartNode_ui = class("ExtensionPartNode_ui")

--#ui propertys


--#function
function ExtensionPartNode_ui:create(owner, viewType, paramTable)
	local ret = ExtensionPartNode_ui.new()
	CustomUtility:LoadUi("ExtensionPartNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ExtensionPartNode_ui:initLang()
	LabelSmoker:setText(self.m_level, "9700206")
end

function ExtensionPartNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExtensionPartNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ExtensionPartNode_ui

