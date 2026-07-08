----------------------------
-- Author: Elex
-- Date: 2022-06-28 Tuesday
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
local SeaWarStatisticsPointsCell_ui = class("SeaWarStatisticsPointsCell_ui")

--#ui propertys


--#function
function SeaWarStatisticsPointsCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarStatisticsPointsCell_ui.new()
	CustomUtility:LoadUi("SeaWarStatisticsPointsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarStatisticsPointsCell_ui:initLang()
end

function SeaWarStatisticsPointsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarStatisticsPointsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarStatisticsPointsCell_ui

