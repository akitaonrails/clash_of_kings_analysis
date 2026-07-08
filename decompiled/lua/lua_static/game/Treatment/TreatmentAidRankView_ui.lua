----------------------------
-- Author: Elex
-- Date: 2026-01-05 Monday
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
local TreatmentAidRankView_ui = class("TreatmentAidRankView_ui")

--#ui propertys


--#function
function TreatmentAidRankView_ui:create(owner, viewType, paramTable)
	local ret = TreatmentAidRankView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TreatmentAidRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreatmentAidRankView_ui:initLang()
	LabelSmoker:setText(self.m_textTitle1, "105557")
	LabelSmoker:setText(self.m_textTitle2, "52661620")
	LabelSmoker:setText(self.m_textTitle3, "52661621")
	LabelSmoker:setText(self.m_lbNoData, "138130")
end

function TreatmentAidRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreatmentAidRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreatmentAidRankView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function TreatmentAidRankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return TreatmentAidRankView_ui

