----------------------------
-- Author: Elex
-- Date: 2025-11-14 Friday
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
local AbyssWarJumpCell_ui = class("AbyssWarJumpCell_ui")

--#ui propertys


--#function
function AbyssWarJumpCell_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarJumpCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarJumpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarJumpCell_ui:initLang()
end

function AbyssWarJumpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarJumpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarJumpCell_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return AbyssWarJumpCell_ui

