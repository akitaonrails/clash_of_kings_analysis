----------------------------
-- Author: Elex
-- Date: 2025-03-14 Friday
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
local OLegendElfTipsView_ui = class("OLegendElfTipsView_ui")

--#ui propertys


--#function
function OLegendElfTipsView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfTipsView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("OLegendElfTipsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfTipsView_ui:initLang()
	ButtonSmoker:setText(self.m_btnLeft, "52903934")
	ButtonSmoker:setText(self.m_btnRight, "52903935")
end

function OLegendElfTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendElfTipsView_ui:onBtnLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeftClick", pSender, event)
end

function OLegendElfTipsView_ui:onBtnRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRightClick", pSender, event)
end

function OLegendElfTipsView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

return OLegendElfTipsView_ui

