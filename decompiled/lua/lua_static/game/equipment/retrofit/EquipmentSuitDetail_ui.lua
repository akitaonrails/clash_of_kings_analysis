----------------------------
-- Author: Elex
-- Date: 2022-10-08 Saturday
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
local EquipmentSuitDetail_ui = class("EquipmentSuitDetail_ui")

--#ui propertys


--#function
function EquipmentSuitDetail_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSuitDetail_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("EquipmentSuitDetail.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSuitDetail_ui:initLang()
end

function EquipmentSuitDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSuitDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentSuitDetail_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function EquipmentSuitDetail_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function EquipmentSuitDetail_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function EquipmentSuitDetail_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

return EquipmentSuitDetail_ui

