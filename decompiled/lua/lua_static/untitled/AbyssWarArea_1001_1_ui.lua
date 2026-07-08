----------------------------
-- Author: Elex
-- Date: 2025-12-19 Friday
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
local AbyssWarArea_1001_1_ui = class("AbyssWarArea_1001_1_ui")

--#ui propertys


--#function
function AbyssWarArea_1001_1_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarArea_1001_1_ui.new()
	CustomUtility:LoadUi("AbyssWarArea_1001_1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarArea_1001_1_ui:initLang()
end

function AbyssWarArea_1001_1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarArea_1001_1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarArea_1001_1_ui

