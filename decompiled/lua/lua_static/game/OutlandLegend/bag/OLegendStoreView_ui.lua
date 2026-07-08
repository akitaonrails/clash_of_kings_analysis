----------------------------
-- Author: Elex
-- Date: 2025-01-06 Monday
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
local OLegendStoreView_ui = class("OLegendStoreView_ui")

--#ui propertys


--#function
function OLegendStoreView_ui:create(owner, viewType, paramTable)
	local ret = OLegendStoreView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("OLegendStoreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendStoreView_ui:initLang()
	LabelSmoker:setText(self.m_lbTip, "149254")
end

function OLegendStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendStoreView_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function OLegendStoreView_ui:onFilterClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFilterClick", pSender, event)
end

function OLegendStoreView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function OLegendStoreView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return OLegendStoreView_ui

