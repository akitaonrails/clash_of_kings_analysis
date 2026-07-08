----------------------------
-- Author: Elex
-- Date: 2020-03-05 Thursday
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
local LordsTerritoryTaxView_ui = class("LordsTerritoryTaxView_ui")

--#ui propertys


--#function
function LordsTerritoryTaxView_ui:create(owner, viewType, paramTable)
	local ret = LordsTerritoryTaxView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("LordsTerritoryTaxView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordsTerritoryTaxView_ui:initLang()
	LabelSmoker:setText(self.m_lblRankDes1, "170008")
	LabelSmoker:setText(self.m_lblTax, "624518")
	LabelSmoker:setText(self.m_lblNumDes1, "624506")
	LabelSmoker:setText(self.m_lblNumDesTemp, "624506")
	LabelSmoker:setText(self.m_lblNumDes2, "624521")
	LabelSmoker:setText(self.m_lblNumDes2temp, "624521")
	LabelSmoker:setText(self.m_nodeTxt1_1, "624507")
	LabelSmoker:setText(self.m_nodeTxt1_3, "624511")
	LabelSmoker:setText(self.m_nodeTxt2_1, "624508")
	LabelSmoker:setText(self.m_nodeTxt2_3, "624512")
	LabelSmoker:setText(self.m_nodeTxt3_1, "624509")
	LabelSmoker:setText(self.m_nodeTxt3_3, "624513")
	LabelSmoker:setText(self.m_nodeTxt4_1, "624510")
	LabelSmoker:setText(self.m_nodeTxt4_3, "624514")
	ButtonSmoker:setText(self.m_btnTax, "624515")
	ButtonSmoker:setText(self.m_btnForceTax, "624516")
end

function LordsTerritoryTaxView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordsTerritoryTaxView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordsTerritoryTaxView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function LordsTerritoryTaxView_ui:onClickTaxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTaxBtn", pSender, event)
end

function LordsTerritoryTaxView_ui:onClickForceTaxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickForceTaxBtn", pSender, event)
end

return LordsTerritoryTaxView_ui

