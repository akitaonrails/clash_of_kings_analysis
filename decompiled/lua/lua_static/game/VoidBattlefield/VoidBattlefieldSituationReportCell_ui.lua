----------------------------
-- Author: Elex
-- Date: 2019-02-22 Friday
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
local VoidBattlefieldSituationReportCell_ui = class("VoidBattlefieldSituationReportCell_ui")

--#ui propertys


--#function
function VoidBattlefieldSituationReportCell_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldSituationReportCell_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldSituationReportCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldSituationReportCell_ui:initLang()
end

function VoidBattlefieldSituationReportCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldSituationReportCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return VoidBattlefieldSituationReportCell_ui

