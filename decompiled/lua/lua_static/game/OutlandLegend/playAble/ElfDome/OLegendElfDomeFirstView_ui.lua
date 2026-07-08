----------------------------
-- Author: Elex
-- Date: 2025-02-24 Monday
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
local OLegendElfDomeFirstView_ui = class("OLegendElfDomeFirstView_ui")

--#ui propertys


--#function
function OLegendElfDomeFirstView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfDomeFirstView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendElfMoorFirstView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfDomeFirstView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTFBack, "52903778")
	ButtonSmoker:setText(self.m_pControlGo, "52903091")
	ButtonSmoker:setText(self.m_pControlButton39, "169780")
end

function OLegendElfDomeFirstView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfDomeFirstView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendElfDomeFirstView_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

function OLegendElfDomeFirstView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

function OLegendElfDomeFirstView_ui:onButtonLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonLevel", pSender, event)
end

function OLegendElfDomeFirstView_ui:onButtonLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonLevel", pSender, event)
end

return OLegendElfDomeFirstView_ui

