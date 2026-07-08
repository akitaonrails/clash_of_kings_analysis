----------------------------
-- Author: Elex
-- Date: 2026-05-13 Wednesday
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
local PaoKuMainLevelNode_3_1_ui = class("PaoKuMainLevelNode_3_1_ui")

--#ui propertys


--#function
function PaoKuMainLevelNode_3_1_ui:create(owner, viewType, paramTable)
	local ret = PaoKuMainLevelNode_3_1_ui.new()
	CustomUtility:LoadUi("PaoKuMainLevelNode_3_1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuMainLevelNode_3_1_ui:initLang()
end

function PaoKuMainLevelNode_3_1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuMainLevelNode_3_1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PaoKuMainLevelNode_3_1_ui

