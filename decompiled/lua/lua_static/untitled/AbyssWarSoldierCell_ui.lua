----------------------------
-- Author: Elex
-- Date: 2026-01-05 Monday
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
local AbyssWarSoldierCell_ui = class("AbyssWarSoldierCell_ui")

--#ui propertys


--#function
function AbyssWarSoldierCell_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarSoldierCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarSoldierCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarSoldierCell_ui:initLang()
end

function AbyssWarSoldierCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarSoldierCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarSoldierCell_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function AbyssWarSoldierCell_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return AbyssWarSoldierCell_ui

