----------------------------
-- Author: Elex
-- Date: 2025-04-17 Thursday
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
local OutlandLegendPage1_ui = class("OutlandLegendPage1_ui")

--#ui propertys


--#function
function OutlandLegendPage1_ui:create(owner, viewType, paramTable)
	local ret = OutlandLegendPage1_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OutlandLegendPage1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OutlandLegendPage1_ui:initLang()
end

function OutlandLegendPage1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OutlandLegendPage1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OutlandLegendPage1_ui

