----------------------------
-- Author: Elex
-- Date: 2025-01-06 Monday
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
local OLegendHideProCell_ui = class("OLegendHideProCell_ui")

--#ui propertys


--#function
function OLegendHideProCell_ui:create(owner, viewType, paramTable)
	local ret = OLegendHideProCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendHideProCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendHideProCell_ui:initLang()
end

function OLegendHideProCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendHideProCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendHideProCell_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendHideProCell_ui

