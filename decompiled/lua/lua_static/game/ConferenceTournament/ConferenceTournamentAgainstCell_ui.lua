----------------------------
-- Author: Elex
-- Date: 2021-08-17 Tuesday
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
local ConferenceTournamentAgainstCell_ui = class("ConferenceTournamentAgainstCell_ui")

--#ui propertys


--#function
function ConferenceTournamentAgainstCell_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentAgainstCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ConferenceTournamentAgainstCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentAgainstCell_ui:initLang()
end

function ConferenceTournamentAgainstCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentAgainstCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConferenceTournamentAgainstCell_ui

