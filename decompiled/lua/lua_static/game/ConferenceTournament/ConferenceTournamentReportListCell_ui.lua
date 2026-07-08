----------------------------
-- Author: Elex
-- Date: 2021-08-19 Thursday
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
local ConferenceTournamentReportListCell_ui = class("ConferenceTournamentReportListCell_ui")

--#ui propertys


--#function
function ConferenceTournamentReportListCell_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentReportListCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ConferenceTournamentReportListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentReportListCell_ui:initLang()
	LabelSmoker:setText(self.m_lbl1, "105519")
end

function ConferenceTournamentReportListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentReportListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConferenceTournamentReportListCell_ui

