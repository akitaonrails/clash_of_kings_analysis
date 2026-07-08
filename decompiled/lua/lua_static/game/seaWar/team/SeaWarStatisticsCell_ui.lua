----------------------------
-- Author: Elex
-- Date: 2022-07-19 Tuesday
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
local SeaWarStatisticsCell_ui = class("SeaWarStatisticsCell_ui")

--#ui propertys


--#function
function SeaWarStatisticsCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarStatisticsCell_ui.new()
	CustomUtility:DoRes(512, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SeaWarStatisticsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarStatisticsCell_ui:initLang()
end

function SeaWarStatisticsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarStatisticsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarStatisticsCell_ui

