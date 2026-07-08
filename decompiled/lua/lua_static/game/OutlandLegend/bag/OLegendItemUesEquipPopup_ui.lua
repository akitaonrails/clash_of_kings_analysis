----------------------------
-- Author: Elex
-- Date: 2024-12-17 Tuesday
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
local OLegendItemUesEquipPopup_ui = class("OLegendItemUesEquipPopup_ui")

--#ui propertys


--#function
function OLegendItemUesEquipPopup_ui:create(owner, viewType, paramTable)
	local ret = OLegendItemUesEquipPopup_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendItemUesEquipPopup.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendItemUesEquipPopup_ui:initLang()
end

function OLegendItemUesEquipPopup_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendItemUesEquipPopup_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendItemUesEquipPopup_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

function OLegendItemUesEquipPopup_ui:onButtonUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonUse", pSender, event)
end

return OLegendItemUesEquipPopup_ui

