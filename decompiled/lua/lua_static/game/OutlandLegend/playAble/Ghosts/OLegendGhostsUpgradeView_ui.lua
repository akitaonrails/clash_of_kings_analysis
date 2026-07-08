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
local OLegendGhostsUpgradeView_ui = class("OLegendGhostsUpgradeView_ui")

--#ui propertys


--#function
function OLegendGhostsUpgradeView_ui:create(owner, viewType, paramTable)
	local ret = OLegendGhostsUpgradeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendGhostsUpgradeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendGhostsUpgradeView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelMax, "52903828")
end

function OLegendGhostsUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendGhostsUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendGhostsUpgradeView_ui:onButtonWall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonWall", pSender, event)
end

function OLegendGhostsUpgradeView_ui:onButtonTower(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonTower", pSender, event)
end

function OLegendGhostsUpgradeView_ui:onButtonCrossbow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonCrossbow", pSender, event)
end

function OLegendGhostsUpgradeView_ui:onButtonDrum(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonDrum", pSender, event)
end

function OLegendGhostsUpgradeView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

function OLegendGhostsUpgradeView_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

return OLegendGhostsUpgradeView_ui

