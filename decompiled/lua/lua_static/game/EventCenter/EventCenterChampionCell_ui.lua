----------------------------
-- Author: Elex
-- Date: 2021-04-23 Friday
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
local EventCenterChampionCell_ui = class("EventCenterChampionCell_ui")

--#ui propertys


--#function
function EventCenterChampionCell_ui:create(owner, viewType, paramTable)
	local ret = EventCenterChampionCell_ui.new()
	CustomUtility:LoadUi("EventCenterChampionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EventCenterChampionCell_ui:initLang()
end

function EventCenterChampionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EventCenterChampionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EventCenterChampionCell_ui

