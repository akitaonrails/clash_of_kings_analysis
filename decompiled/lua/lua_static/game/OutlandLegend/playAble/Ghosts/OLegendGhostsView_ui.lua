----------------------------
-- Author: Elex
-- Date: 2025-03-17 Monday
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
local OLegendGhostsView_ui = class("OLegendGhostsView_ui")

--#ui propertys


--#function
function OLegendGhostsView_ui:create(owner, viewType, paramTable)
	local ret = OLegendGhostsView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendGhostsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendGhostsView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTFBack, "52903830")
	ButtonSmoker:setText(self.m_pControlGo, "52903832")
	ButtonSmoker:setText(self.m_pControlButton39, "52903831")
end

function OLegendGhostsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendGhostsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendGhostsView_ui:onButtonCrossbow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonCrossbow", pSender, event)
end

function OLegendGhostsView_ui:onButtonTower(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonTower", pSender, event)
end

function OLegendGhostsView_ui:onButtonDrum(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonDrum", pSender, event)
end

function OLegendGhostsView_ui:onButtonSwitchState(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonSwitchState", pSender, event)
end

function OLegendGhostsView_ui:onButtonInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonInfo", pSender, event)
end

function OLegendGhostsView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

function OLegendGhostsView_ui:onButtonTouchLayer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonTouchLayer", pSender, event)
end

function OLegendGhostsView_ui:onButtonWall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonWall", pSender, event)
end

function OLegendGhostsView_ui:onButtonBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonBack", pSender, event)
end

return OLegendGhostsView_ui

