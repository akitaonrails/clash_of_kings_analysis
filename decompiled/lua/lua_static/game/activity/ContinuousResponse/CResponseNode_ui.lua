----------------------------
-- Author: Elex
-- Date: 2025-09-04 Thursday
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
local CResponseNode_ui = class("CResponseNode_ui")

--#ui propertys


--#function
function CResponseNode_ui:create(owner, viewType, paramTable)
	local ret = CResponseNode_ui.new()
	CustomUtility:LoadUi("CResponseNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CResponseNode_ui:initLang()
end

function CResponseNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CResponseNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CResponseNode_ui

