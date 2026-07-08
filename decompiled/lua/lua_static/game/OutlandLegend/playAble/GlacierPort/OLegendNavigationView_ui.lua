----------------------------
-- Author: Elex
-- Date: 2025-04-03 Thursday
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
local OLegendNavigationView_ui = class("OLegendNavigationView_ui")

--#ui propertys


--#function
function OLegendNavigationView_ui:create(owner, viewType, paramTable)
	local ret = OLegendNavigationView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendNavigationView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendNavigationView_ui:initLang()
	ButtonSmoker:setText(self.m_pControlGo, "3200041")
end

function OLegendNavigationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendNavigationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendNavigationView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

function OLegendNavigationView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendNavigationView_ui

