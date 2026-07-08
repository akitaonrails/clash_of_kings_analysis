----------------------------
-- Author: Elex
-- Date: 2025-11-04 Tuesday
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
local AbyssWarCard_ui = class("AbyssWarCard_ui")

--#ui propertys


--#function
function AbyssWarCard_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarCard_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AbyssWarCard.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarCard_ui:initLang()
end

function AbyssWarCard_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarCard_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarCard_ui

