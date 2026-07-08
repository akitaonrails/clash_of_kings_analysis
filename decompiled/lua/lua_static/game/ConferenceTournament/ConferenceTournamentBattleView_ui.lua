----------------------------
-- Author: Elex
-- Date: 2022-03-29 Tuesday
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
local ConferenceTournamentBattleView_ui = class("ConferenceTournamentBattleView_ui")

--#ui propertys


--#function
function ConferenceTournamentBattleView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentBattleView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ConferenceTournamentBattleView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentBattleView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52248382")
	LabelSmoker:setText(self.m_lblLiveDes, "52248386")
	LabelSmoker:setText(self.m_lblVideoDes, "52248362")
	LabelSmoker:setText(self.m_lblOwnNumDes, "52248385")
	LabelSmoker:setText(self.m_lblRdes1, "52248379")
	LabelSmoker:setText(self.m_lblRdes2, "52248379")
end

function ConferenceTournamentBattleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentBattleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConferenceTournamentBattleView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function ConferenceTournamentBattleView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function ConferenceTournamentBattleView_ui:onClickBattleReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBattleReport", pSender, event)
end

function ConferenceTournamentBattleView_ui:onClickBattleReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBattleReport", pSender, event)
end

function ConferenceTournamentBattleView_ui:onClickStart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStart", pSender, event)
end

function ConferenceTournamentBattleView_ui:onClickPause(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPause", pSender, event)
end

function ConferenceTournamentBattleView_ui:onClickAccelerate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAccelerate", pSender, event)
end

return ConferenceTournamentBattleView_ui

