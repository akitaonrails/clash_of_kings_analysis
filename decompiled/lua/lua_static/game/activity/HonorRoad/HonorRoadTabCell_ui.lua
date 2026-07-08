----------------------------
-- Author: Elex
-- Date: 2019-04-23 Tuesday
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
local HonorRoadTabCell_ui = class("HonorRoadTabCell_ui")

--#ui propertys


--#function
function HonorRoadTabCell_ui:create(owner, viewType, paramTable)
	local ret = HonorRoadTabCell_ui.new()
	CustomUtility:LoadUi("HonorRoadTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HonorRoadTabCell_ui:initLang()
end

function HonorRoadTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HonorRoadTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HonorRoadTabCell_ui

