----------------------------
-- Author: Elex
-- Date: 2026-01-21 Wednesday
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
local AbyssWarMapView_ui = class("AbyssWarMapView_ui")

--#ui propertys


--#function
function AbyssWarMapView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarMapView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AbyssWarMapView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarMapView_ui:initLang()
end

function AbyssWarMapView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarMapView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarMapView_ui

