----------------------------
-- Author: Elex
-- Date: 2025-11-11 Tuesday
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
local AbyssWarMilestoneCell_ui = class("AbyssWarMilestoneCell_ui")

--#ui propertys


--#function
function AbyssWarMilestoneCell_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarMilestoneCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AbyssWarMilestoneCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarMilestoneCell_ui:initLang()
end

function AbyssWarMilestoneCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarMilestoneCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarMilestoneCell_ui

