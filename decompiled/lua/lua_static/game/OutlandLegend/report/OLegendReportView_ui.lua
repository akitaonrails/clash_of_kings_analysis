----------------------------
-- Author: Elex
-- Date: 2024-10-31 Thursday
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
local OLegendReportView_ui = class("OLegendReportView_ui")

--#ui propertys


--#function
function OLegendReportView_ui:create(owner, viewType, paramTable)
	local ret = OLegendReportView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendReportView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendReportView_ui:initLang()
	LabelSmoker:setText(self.m_lbTip, "149254")
	LabelSmoker:setText(self.m_titleTxt, "52902683")
	ButtonSmoker:setText(self.m_tabBtn1, "52902683")
	ButtonSmoker:setText(self.m_tabBtn2, "52902687")
end

function OLegendReportView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendReportView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendReportView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function OLegendReportView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function OLegendReportView_ui:onClickChangePage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangePage", pSender, event)
end

function OLegendReportView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function OLegendReportView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return OLegendReportView_ui

