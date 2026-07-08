----------------------------
-- Author: Elex
-- Date: 2023-09-06 Wednesday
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
local ConferenceTournamentEntranceView_ui = class("ConferenceTournamentEntranceView_ui")

--#ui propertys


--#function
function ConferenceTournamentEntranceView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentEntranceView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ConferenceTournamentEntranceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConferenceTournamentEntranceView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52248325")
	LabelSmoker:setText(self.m_lblPetName, "52248411")
	LabelSmoker:setText(self.m_lblSeasonDes, "52248803")
end

function ConferenceTournamentEntranceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentEntranceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConferenceTournamentEntranceView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onClickBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBattle", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onClickRankOwn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankOwn", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onClickRankAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankAll", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onClickNcPet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNcPet", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onClickSeasonDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSeasonDetail", pSender, event)
end

function ConferenceTournamentEntranceView_ui:onClickSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSign", pSender, event)
end

return ConferenceTournamentEntranceView_ui

