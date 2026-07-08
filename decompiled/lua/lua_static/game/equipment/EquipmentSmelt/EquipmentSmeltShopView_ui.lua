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
local EquipmentSmeltShopView_ui = class("EquipmentSmeltShopView_ui")

--#ui propertys


--#function
function EquipmentSmeltShopView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSmeltShopView_ui.new()
	CustomUtility:LoadUi("EquipmentSmeltShopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSmeltShopView_ui:initLang()
end

function EquipmentSmeltShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSmeltShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentSmeltShopView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function EquipmentSmeltShopView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return EquipmentSmeltShopView_ui

