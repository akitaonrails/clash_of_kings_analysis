----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local OLegendElfDreamView_ui = class("OLegendElfDreamView_ui")

--#ui propertys


--#function
function OLegendElfDreamView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfDreamView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendElfDreamView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfDreamView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTFBack, "52903944")
	ButtonSmoker:setText(self.m_pControlButton39, "52903831")
end

function OLegendElfDreamView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfDreamView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendElfDreamView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

function OLegendElfDreamView_ui:onButtonOpenTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonOpenTips", pSender, event)
end

function OLegendElfDreamView_ui:onButtonOpenTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonOpenTips", pSender, event)
end

function OLegendElfDreamView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendElfDreamView_ui

