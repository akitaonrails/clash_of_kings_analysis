----------------------------
-- Author: Elex
-- Date: 2020-08-11 Tuesday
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
local StatisticsCell_ui = class("StatisticsCell_ui")

--#ui propertys


--#function
function StatisticsCell_ui:create(owner, viewType, paramTable)
	local ret = StatisticsCell_ui.new()
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("WorldCraftStatisticsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StatisticsCell_ui:initLang()
end

function StatisticsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StatisticsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return StatisticsCell_ui

