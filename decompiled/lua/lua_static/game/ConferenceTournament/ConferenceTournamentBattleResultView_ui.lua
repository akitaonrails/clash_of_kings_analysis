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
local ConferenceTournamentBattleResultView_ui = class("ConferenceTournamentBattleResultView_ui")

--#ui propertys


--#function
function ConferenceTournamentBattleResultView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentBattleResultView_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:LoadUi("ConferenceTournamentBattleResultView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentBattleResultView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "4514077")
	LabelSmoker:setText(self.m_lblRdes2, "52248379")
	LabelSmoker:setText(self.m_lblRdes1, "52248379")
	LabelSmoker:setText(self.m_lbl4, "52248393")
end

function ConferenceTournamentBattleResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentBattleResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConferenceTournamentBattleResultView_ui

