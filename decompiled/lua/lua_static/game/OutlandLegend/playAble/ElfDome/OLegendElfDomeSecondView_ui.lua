----------------------------
-- Author: Elex
-- Date: 2025-02-20 Thursday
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
local OLegendElfDomeSecondView_ui = class("OLegendElfDomeSecondView_ui")

--#ui propertys


--#function
function OLegendElfDomeSecondView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfDomeSecondView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendElfMoorSecondView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfDomeSecondView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTFBack, "52903778")
	ButtonSmoker:setText(self.m_pControlButton39, "169780")
end

function OLegendElfDomeSecondView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfDomeSecondView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendElfDomeSecondView_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

function OLegendElfDomeSecondView_ui:onButtonLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonLevel", pSender, event)
end

function OLegendElfDomeSecondView_ui:onButtonLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonLevel", pSender, event)
end

return OLegendElfDomeSecondView_ui

