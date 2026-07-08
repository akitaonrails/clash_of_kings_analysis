----------------------------
-- Author: Elex
-- Date: 2023-09-08 Friday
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
local ConferenceTournamentSeasonDetailView_ui = class("ConferenceTournamentSeasonDetailView_ui")

--#ui propertys


--#function
function ConferenceTournamentSeasonDetailView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentSeasonDetailView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ConferenceTournamentSeasonDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentSeasonDetailView_ui:initLang()
	LabelSmoker:setText(self.m_lblSeasonDes, "52575054")
end

function ConferenceTournamentSeasonDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentSeasonDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConferenceTournamentSeasonDetailView_ui

