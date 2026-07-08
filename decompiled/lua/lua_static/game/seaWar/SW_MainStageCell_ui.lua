----------------------------
-- Author: Elex
-- Date: 2022-01-12 Wednesday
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
local SW_MainStageCell_ui = class("SW_MainStageCell_ui")

--#ui propertys


--#function
function SW_MainStageCell_ui:create(owner, viewType, paramTable)
	local ret = SW_MainStageCell_ui.new()
	CustomUtility:LoadUi("SW_MainStageCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SW_MainStageCell_ui:initLang()
end

function SW_MainStageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SW_MainStageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SW_MainStageCell_ui

