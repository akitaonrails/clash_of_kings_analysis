----------------------------
-- Author: Elex
-- Date: 2023-10-17 Tuesday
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
local AllianceTerritoryView_ui = class("AllianceTerritoryView_ui")

--#ui propertys


--#function
function AllianceTerritoryView_ui:create(owner, viewType, paramTable)
	local ret = AllianceTerritoryView_ui.new()
	CustomUtility:LoadUi("AllianceTerritoryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceTerritoryView_ui:initLang()
	ButtonSmoker:setText(self.m_btnTax, "102220")
	ButtonSmoker:setText(self.m_btnTerritory, "164214")
end

function AllianceTerritoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceTerritoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceTerritoryView_ui:onClickSandBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSandBtn", pSender, event)
end

function AllianceTerritoryView_ui:onClickCarbiteBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCarbiteBtn", pSender, event)
end

function AllianceTerritoryView_ui:onClickMarbleBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarbleBtn", pSender, event)
end

function AllianceTerritoryView_ui:onClickGraniteBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGraniteBtn", pSender, event)
end

function AllianceTerritoryView_ui:onClickLimeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLimeBtn", pSender, event)
end

function AllianceTerritoryView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceTerritoryView_ui:onClickTaxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTaxBtn", pSender, event)
end

function AllianceTerritoryView_ui:onClickTerritoryBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTerritoryBtn", pSender, event)
end

function AllianceTerritoryView_ui:onClickTreeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTreeBtn", pSender, event)
end

function AllianceTerritoryView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function AllianceTerritoryView_ui:onClickBuildUpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuildUpBtn", pSender, event)
end

function AllianceTerritoryView_ui:onClickAllianceSkinBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllianceSkinBtn", pSender, event)
end

return AllianceTerritoryView_ui

