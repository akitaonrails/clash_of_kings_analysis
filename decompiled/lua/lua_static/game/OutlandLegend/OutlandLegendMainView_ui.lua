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
local OutlandLegendMainView_ui = class("OutlandLegendMainView_ui")

--#ui propertys


--#function
function OutlandLegendMainView_ui:create(owner, viewType, paramTable)
	local ret = OutlandLegendMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OutlandLegendMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OutlandLegendMainView_ui:initLang()
end

function OutlandLegendMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OutlandLegendMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OutlandLegendMainView_ui:onMPointListView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMPointListView", pSender, event)
end

function OutlandLegendMainView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function OutlandLegendMainView_ui:onBackCommon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackCommon", pSender, event)
end

function OutlandLegendMainView_ui:onButtonFight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonFight", pSender, event)
end

return OutlandLegendMainView_ui

