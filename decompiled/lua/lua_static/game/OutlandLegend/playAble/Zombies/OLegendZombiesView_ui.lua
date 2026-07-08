----------------------------
-- Author: Elex
-- Date: 2025-02-25 Tuesday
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
local OLegendZombiesView_ui = class("OLegendZombiesView_ui")

--#ui propertys


--#function
function OLegendZombiesView_ui:create(owner, viewType, paramTable)
	local ret = OLegendZombiesView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendZombiesView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendZombiesView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF11, "52903090")
	LabelSmoker:setText(self.m_pLabelTTFBack, "52903775")
	ButtonSmoker:setText(self.m_pControlButton39, "169780")
end

function OLegendZombiesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendZombiesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendZombiesView_ui:onButtonStart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonStart", pSender, event)
end

function OLegendZombiesView_ui:onUseButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseButton2", pSender, event)
end

function OLegendZombiesView_ui:onButtonBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBack", pSender, event)
end

function OLegendZombiesView_ui:onButtonBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBack", pSender, event)
end

return OLegendZombiesView_ui

