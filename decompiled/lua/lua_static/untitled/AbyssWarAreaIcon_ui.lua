----------------------------
-- Author: Elex
-- Date: 2025-12-29 Monday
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
local AbyssWarAreaIcon_ui = class("AbyssWarAreaIcon_ui")

--#ui propertys


--#function
function AbyssWarAreaIcon_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarAreaIcon_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AbyssWarAreaIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarAreaIcon_ui:initLang()
end

function AbyssWarAreaIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarAreaIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarAreaIcon_ui

