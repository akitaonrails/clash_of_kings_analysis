----------------------------
-- Author: Elex
-- Date: 2026-06-04 Thursday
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
local NewAllianceBossSummonView_ui = class("NewAllianceBossSummonView_ui")

--#ui propertys


--#function
function NewAllianceBossSummonView_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossSummonView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewAllianceBossSummonView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossSummonView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	LabelSmoker:setText(self.m_dLab, "380020")
	LabelSmoker:setText(self.m_hLab, "105591")
	LabelSmoker:setText(self.m_mLab, "105590")
	LabelSmoker:setText(self.m_pLabelTTF66, "52793248")
	ButtonSmoker:setText(self.m_goToBtn, "167546")
end

function NewAllianceBossSummonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossSummonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceBossSummonView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function NewAllianceBossSummonView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function NewAllianceBossSummonView_ui:onAppointmentClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAppointmentClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onControlButton67(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton67", pSender, event)
end

function NewAllianceBossSummonView_ui:onClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onDateSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDateSelectClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onDateSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDateSelectClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onDateSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDateSelectClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onSummonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSummonClick", pSender, event)
end

function NewAllianceBossSummonView_ui:onGoToClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoToClick", pSender, event)
end

return NewAllianceBossSummonView_ui

