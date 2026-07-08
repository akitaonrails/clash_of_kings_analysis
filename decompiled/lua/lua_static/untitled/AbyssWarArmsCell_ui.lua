----------------------------
-- Author: Elex
-- Date: 2025-12-02 Tuesday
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
local AbyssWarArmsCell_ui = class("AbyssWarArmsCell_ui")

--#ui propertys


--#function
function AbyssWarArmsCell_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarArmsCell_ui.new()
	CustomUtility:LoadUi("AbyssWarArmsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarArmsCell_ui:initLang()
end

function AbyssWarArmsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarArmsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarArmsCell_ui

