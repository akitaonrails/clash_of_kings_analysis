----------------------------
-- Author: Elex
-- Date: 2024-12-30 Monday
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
local OLegendItemUesEnergyView_ui = class("OLegendItemUesEnergyView_ui")

--#ui propertys


--#function
function OLegendItemUesEnergyView_ui:create(owner, viewType, paramTable)
	local ret = OLegendItemUesEnergyView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendItemUesEnergyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendItemUesEnergyView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelNothing, "52903491")
	ButtonSmoker:setText(self.m_useBtn, "9401042")
end

function OLegendItemUesEnergyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendItemUesEnergyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendItemUesEnergyView_ui:onButtonUes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUes", pSender, event)
end

function OLegendItemUesEnergyView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

return OLegendItemUesEnergyView_ui

