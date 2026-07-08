----------------------------
-- Author: Elex
-- Date: 2020-01-08 Wednesday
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
local CiviMiracleDefenceReportCell_ui = class("CiviMiracleDefenceReportCell_ui")

--#ui propertys


--#function
function CiviMiracleDefenceReportCell_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceReportCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleDefenceReportCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceReportCell_ui:initLang()
end

function CiviMiracleDefenceReportCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceReportCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleDefenceReportCell_ui

