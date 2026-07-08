----------------------------
-- Author: Elex
-- Date: 2025-06-04 Wednesday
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
local ConsumNode_v2025_ui = class("ConsumNode_v2025_ui")

--#ui propertys


--#function
function ConsumNode_v2025_ui:create(owner, viewType, paramTable)
	local ret = ConsumNode_v2025_ui.new()
	CustomUtility:LoadUi("ConsumNode_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConsumNode_v2025_ui:initLang()
end

function ConsumNode_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConsumNode_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConsumNode_v2025_ui:onClickItem2Add(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItem2Add", pSender, event)
end

return ConsumNode_v2025_ui

