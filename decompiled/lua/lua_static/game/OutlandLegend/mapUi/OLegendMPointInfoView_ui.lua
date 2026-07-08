----------------------------
-- Author: Elex
-- Date: 2025-01-14 Tuesday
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
local OLegendMPointInfoView_ui = class("OLegendMPointInfoView_ui")

--#ui propertys


--#function
function OLegendMPointInfoView_ui:create(owner, viewType, paramTable)
	local ret = OLegendMPointInfoView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendMPointInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendMPointInfoView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelGo, "3200041")
end

function OLegendMPointInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendMPointInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendMPointInfoView_ui:onCloseSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseSelf", pSender, event)
end

function OLegendMPointInfoView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendMPointInfoView_ui

