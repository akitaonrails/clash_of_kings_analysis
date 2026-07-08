----------------------------
-- Author: Elex
-- Date: 2023-08-03 Thursday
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
local PveEquipmentBagView_ui = class("PveEquipmentBagView_ui")

--#ui propertys


--#function
function PveEquipmentBagView_ui:create(owner, viewType, paramTable)
	local ret = PveEquipmentBagView_ui.new()
	CustomUtility:LoadUi("PveEquipmentBagView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveEquipmentBagView_ui:initLang()
end

function PveEquipmentBagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveEquipmentBagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveEquipmentBagView_ui:onControlButton21(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton21", pSender, event)
end

function PveEquipmentBagView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function PveEquipmentBagView_ui:onInEquipClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInEquipClick", pSender, event)
end

function PveEquipmentBagView_ui:onInEquipClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInEquipClick", pSender, event)
end

function PveEquipmentBagView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return PveEquipmentBagView_ui

