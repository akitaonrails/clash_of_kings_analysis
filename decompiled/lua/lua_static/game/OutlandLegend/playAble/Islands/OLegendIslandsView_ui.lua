----------------------------
-- Author: Elex
-- Date: 2025-04-18 Friday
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
local OLegendIslandsView_ui = class("OLegendIslandsView_ui")

--#ui propertys


--#function
function OLegendIslandsView_ui:create(owner, viewType, paramTable)
	local ret = OLegendIslandsView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendIslandsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendIslandsView_ui:initLang()
end

function OLegendIslandsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendIslandsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendIslandsView_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

function OLegendIslandsView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendIslandsView_ui

