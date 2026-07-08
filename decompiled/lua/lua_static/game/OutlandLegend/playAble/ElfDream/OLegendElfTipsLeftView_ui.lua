----------------------------
-- Author: Elex
-- Date: 2025-03-25 Tuesday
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
local OLegendElfTipsLeftView_ui = class("OLegendElfTipsLeftView_ui")

--#ui propertys


--#function
function OLegendElfTipsLeftView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfTipsLeftView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendElfTipsLeftView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfTipsLeftView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelUse, "102104")
	LabelSmoker:setText(self.m_pDreamLabel, "52903931")
end

function OLegendElfTipsLeftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfTipsLeftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendElfTipsLeftView_ui:onButtonUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUpgrade", pSender, event)
end

return OLegendElfTipsLeftView_ui

