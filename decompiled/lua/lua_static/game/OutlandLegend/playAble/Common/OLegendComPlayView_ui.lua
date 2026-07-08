----------------------------
-- Author: Elex
-- Date: 2025-04-24 Thursday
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
local OLegendComPlayView_ui = class("OLegendComPlayView_ui")

--#ui propertys


--#function
function OLegendComPlayView_ui:create(owner, viewType, paramTable)
	local ret = OLegendComPlayView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendComPlayView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendComPlayView_ui:initLang()
end

function OLegendComPlayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendComPlayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendComPlayView_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

return OLegendComPlayView_ui

