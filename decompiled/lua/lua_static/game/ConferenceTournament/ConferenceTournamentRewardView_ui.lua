----------------------------
-- Author: Elex
-- Date: 2021-08-16 Monday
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
local ConferenceTournamentRewardView_ui = class("ConferenceTournamentRewardView_ui")

--#ui propertys


--#function
function ConferenceTournamentRewardView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentRewardView_ui.new()
	CustomUtility:LoadUi("ConferenceTournamentRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "10200569")
end

function ConferenceTournamentRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConferenceTournamentRewardView_ui

