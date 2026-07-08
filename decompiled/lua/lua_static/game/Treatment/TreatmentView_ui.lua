----------------------------
-- Author: Elex
-- Date: 2026-05-15 Friday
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
local TreatmentView_ui = class("TreatmentView_ui")

--#ui propertys


--#function
function TreatmentView_ui:create(owner, viewType, paramTable)
	local ret = TreatmentView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TreatmentView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreatmentView_ui:initLang()
	LabelSmoker:setText(self.m_lbRevivedTxt, "52661610")
	LabelSmoker:setText(self.m_lbSupportReviveTxt, "52661612")
	LabelSmoker:setText(self.m_lbNoData, "52661609")
	ButtonSmoker:setText(self.m_supportBtn, "52661614")
	ButtonSmoker:setText(self.m_reviveBtn, "52661613")
end

function TreatmentView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreatmentView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreatmentView_ui:onClickSupport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSupport", pSender, event)
end

function TreatmentView_ui:onClickRevive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRevive", pSender, event)
end

function TreatmentView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function TreatmentView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return TreatmentView_ui

