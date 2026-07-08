----------------------------
-- Author: Elex
-- Date: 2026-06-03 Wednesday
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
local FightForThroneView_ui = class("FightForThroneView_ui")

--#ui propertys


--#function
function FightForThroneView_ui:create(owner, viewType, paramTable)
	local ret = FightForThroneView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FightForThroneView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FightForThroneView_ui:initLang()
	LabelSmoker:setText(self.m_lbState, "672874")
	LabelSmoker:setText(self.m_rankTxt, "52793400")
	LabelSmoker:setText(self.m_myPointTxt, "52793401")
	LabelSmoker:setText(self.m_rewardTxt, "52793455")
	ButtonSmoker:setText(self.m_treatmentBtn, "52793439")
	ButtonSmoker:setText(self.m_goThroneBtn, "52793393")
end

function FightForThroneView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FightForThroneView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FightForThroneView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FightForThroneView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FightForThroneView_ui:onControlBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlBlock", pSender, event)
end

function FightForThroneView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function FightForThroneView_ui:onClickMyPoint(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMyPoint", pSender, event)
end

function FightForThroneView_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function FightForThroneView_ui:onClickTreatment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTreatment", pSender, event)
end

function FightForThroneView_ui:onClickGoThrone(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoThrone", pSender, event)
end

function FightForThroneView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function FightForThroneView_ui:onClickRewardPre(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPre", pSender, event)
end

return FightForThroneView_ui

