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
local ConferenceTournamentAgainstView_ui = class("ConferenceTournamentAgainstView_ui")

--#ui propertys


--#function
function ConferenceTournamentAgainstView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentAgainstView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ConferenceTournamentAgainstView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentAgainstView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52248377")
	LabelSmoker:setText(self.m_lblTitle3, "52248380")
end

function ConferenceTournamentAgainstView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentAgainstView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConferenceTournamentAgainstView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return ConferenceTournamentAgainstView_ui

