----------------------------
-- Author: Elex
-- Date: 2020-02-24 Monday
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
local AllianceDuelBattleFieldView_ui = class("AllianceDuelBattleFieldView_ui")

--#ui propertys


--#function
function AllianceDuelBattleFieldView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelBattleFieldView_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AllianceDuelBattleFieldView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelBattleFieldView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623901")
	LabelSmoker:setText(self.m_lblBattleRound, "140268")
	LabelSmoker:setText(self.m_lblPreMarch, "624019")
	LabelSmoker:setText(self.m_lblReport, "623936")
	LabelSmoker:setText(self.m_lblDataCompare, "182072")
	LabelSmoker:setText(self.m_lblPlayBack, "623937")
	LabelSmoker:setText(self.m_lblGiveReward, "624062")
	LabelSmoker:setText(self.m_messageText, "105310")
	LabelSmoker:setText(self.m_lblDetect, "624021")
end

function AllianceDuelBattleFieldView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelBattleFieldView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelBattleFieldView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onControlButton83(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton83", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onClickReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReport", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onClickDataCompare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDataCompare", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onClickPlayBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlayBack", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onClickChat(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChat", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onClickSpeed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpeed", pSender, event)
end

function AllianceDuelBattleFieldView_ui:onClickDetect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetect", pSender, event)
end

return AllianceDuelBattleFieldView_ui

