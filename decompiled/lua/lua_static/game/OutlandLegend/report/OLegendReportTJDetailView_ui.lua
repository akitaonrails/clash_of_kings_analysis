----------------------------
-- Author: Elex
-- Date: 2025-01-03 Friday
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
local OLegendReportTJDetailView_ui = class("OLegendReportTJDetailView_ui")

--#ui propertys


--#function
function OLegendReportTJDetailView_ui:create(owner, viewType, paramTable)
	local ret = OLegendReportTJDetailView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendReportTJDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendReportTJDetailView_ui:initLang()
	LabelSmoker:setText(self.m_lbNoEff1, "52903581")
	LabelSmoker:setText(self.m_lbNoEff2, "52903581")
	LabelSmoker:setText(self.m_lbNoEff3, "52903581")
	MarqueeSmoker:setText(self.m_effTxt1, "52902716")
	MarqueeSmoker:setText(self.m_effTxt2, "52902717")
	MarqueeSmoker:setText(self.m_effTxt3, "52902718")
end

function OLegendReportTJDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendReportTJDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendReportTJDetailView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

return OLegendReportTJDetailView_ui

