----------------------------
-- Author: Elex
-- Date: 2020-08-27 Thursday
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
local EquipmentSmeltShopNode_ui = class("EquipmentSmeltShopNode_ui")

--#ui propertys


--#function
function EquipmentSmeltShopNode_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSmeltShopNode_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentSmeltShopNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSmeltShopNode_ui:initLang()
end

function EquipmentSmeltShopNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSmeltShopNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentSmeltShopNode_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function EquipmentSmeltShopNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function EquipmentSmeltShopNode_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return EquipmentSmeltShopNode_ui

