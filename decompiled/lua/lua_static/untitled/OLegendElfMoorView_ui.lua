----------------------------
-- Author: Elex
-- Date: 2024-11-21 Thursday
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
local OLegendElfMoorView_ui = class("OLegendElfMoorView_ui")

--#ui propertys


--#function
function OLegendElfMoorView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfMoorView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendElfMoorView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfMoorView_ui:initLang()
	ButtonSmoker:setText(self.m_pControlGo, "3200041")
end

function OLegendElfMoorView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfMoorView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendElfMoorView_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

function OLegendElfMoorView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendElfMoorView_ui

