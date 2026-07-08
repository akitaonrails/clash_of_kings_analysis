----------------------------
-- Author: Elex
-- Date: 2024-12-26 Thursday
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
local OLegendItemUesEquipmentView_ui = class("OLegendItemUesEquipmentView_ui")

--#ui propertys


--#function
function OLegendItemUesEquipmentView_ui:create(owner, viewType, paramTable)
	local ret = OLegendItemUesEquipmentView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("OLegendItemUesEquipmentView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendItemUesEquipmentView_ui:initLang()
end

function OLegendItemUesEquipmentView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendItemUesEquipmentView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendItemUesEquipmentView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

function OLegendItemUesEquipmentView_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

function OLegendItemUesEquipmentView_ui:onButtonGuide(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGuide", pSender, event)
end

return OLegendItemUesEquipmentView_ui

