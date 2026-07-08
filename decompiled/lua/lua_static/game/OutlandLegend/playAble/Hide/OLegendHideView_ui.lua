----------------------------
-- Author: Elex
-- Date: 2025-01-02 Thursday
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
local OLegendHideView_ui = class("OLegendHideView_ui")

--#ui propertys


--#function
function OLegendHideView_ui:create(owner, viewType, paramTable)
	local ret = OLegendHideView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendHideView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendHideView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF16, "52903130")
end

function OLegendHideView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendHideView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendHideView_ui:onControlButtonInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonInfo", pSender, event)
end

return OLegendHideView_ui

