----------------------------
-- Author: Elex
-- Date: 2025-04-03 Thursday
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
local OLegendElfMoonView_ui = class("OLegendElfMoonView_ui")

--#ui propertys


--#function
function OLegendElfMoonView_ui:create(owner, viewType, paramTable)
	local ret = OLegendElfMoonView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendElfMoonView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendElfMoonView_ui:initLang()
end

function OLegendElfMoonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendElfMoonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendElfMoonView_ui:onButtonOpenTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonOpenTips", pSender, event)
end

function OLegendElfMoonView_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendElfMoonView_ui

