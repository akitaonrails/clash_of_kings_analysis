----------------------------
-- Author: Elex
-- Date: 2025-01-02 Thursday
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
local OLegendIceView_ui = class("OLegendIceView_ui")

--#ui propertys


--#function
function OLegendIceView_ui:create(owner, viewType, paramTable)
	local ret = OLegendIceView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendIceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendIceView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTFBack, "52903743")
	ButtonSmoker:setText(self.m_pControlButton39, "169780")
end

function OLegendIceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendIceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendIceView_ui:onUseButton1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseButton1", pSender, event)
end

function OLegendIceView_ui:onUseButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseButton2", pSender, event)
end

function OLegendIceView_ui:onButtonBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBack", pSender, event)
end

function OLegendIceView_ui:onButtonInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonInfo", pSender, event)
end

return OLegendIceView_ui

