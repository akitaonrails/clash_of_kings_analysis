----------------------------
-- Author: Elex
-- Date: 2025-03-14 Friday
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
local OLegendElfTipsRightView_ui = class("OLegendElfTipsRightView_ui")

--#ui propertys


--#function
function OLegendElfTipsRightView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfTipsRightView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendElfTipsRightView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfTipsRightView_ui:initLang()
end

function OLegendElfTipsRightView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfTipsRightView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OLegendElfTipsRightView_ui

