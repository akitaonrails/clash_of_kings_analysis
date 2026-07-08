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
local ConferenceTournamentSearchReportCell_ui = class("ConferenceTournamentSearchReportCell_ui")

--#ui propertys


--#function
function ConferenceTournamentSearchReportCell_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentSearchReportCell_ui.new()
	CustomUtility:LoadUi("ConferenceTournamentSearchReportCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentSearchReportCell_ui:initLang()
end

function ConferenceTournamentSearchReportCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentSearchReportCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConferenceTournamentSearchReportCell_ui

