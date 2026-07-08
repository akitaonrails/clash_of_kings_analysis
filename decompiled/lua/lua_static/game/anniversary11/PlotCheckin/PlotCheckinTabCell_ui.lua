----------------------------
-- Author: Elex
-- Date: 2025-06-09 Monday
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
local PlotCheckinTabCell_ui = class("PlotCheckinTabCell_ui")

--#ui propertys


--#function
function PlotCheckinTabCell_ui:create(owner, viewType, paramTable)
	local ret = PlotCheckinTabCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PlotCheckinTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlotCheckinTabCell_ui:initLang()
end

function PlotCheckinTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlotCheckinTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PlotCheckinTabCell_ui:onButtonChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonChoose", pSender, event)
end

return PlotCheckinTabCell_ui

