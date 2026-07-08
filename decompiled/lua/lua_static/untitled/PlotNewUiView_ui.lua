----------------------------
-- Author: Elex
-- Date: 2026-03-10 Tuesday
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
local PlotNewUiView_ui = class("PlotNewUiView_ui")

--#ui propertys


--#function
function PlotNewUiView_ui:create(owner, viewType, paramTable)
	local ret = PlotNewUiView_ui.new()
	CustomUtility:DoRes(888, true)
	CustomUtility:LoadUi("PlotNewUiView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlotNewUiView_ui:initLang()
end

function PlotNewUiView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlotNewUiView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PlotNewUiView_ui

