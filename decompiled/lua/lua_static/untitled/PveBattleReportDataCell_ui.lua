----------------------------
-- Author: Elex
-- Date: 2023-08-01 Tuesday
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
local PveBattleReportDataCell_ui = class("PveBattleReportDataCell_ui")

--#ui propertys


--#function
function PveBattleReportDataCell_ui:create(owner, viewType, paramTable)
	local ret = PveBattleReportDataCell_ui.new()
	CustomUtility:LoadUi("PveBattleReportDataCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveBattleReportDataCell_ui:initLang()
end

function PveBattleReportDataCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveBattleReportDataCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PveBattleReportDataCell_ui

