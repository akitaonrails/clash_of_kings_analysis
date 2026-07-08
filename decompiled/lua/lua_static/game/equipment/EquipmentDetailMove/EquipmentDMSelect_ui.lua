----------------------------
-- Author: Elex
-- Date: 2020-10-13 Tuesday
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
local EquipmentDMSelect_ui = class("EquipmentDMSelect_ui")

--#ui propertys


--#function
function EquipmentDMSelect_ui:create(owner, viewType, paramTable)
	local ret = EquipmentDMSelect_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("NewEquipmentDMSelect.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentDMSelect_ui:initLang()
	MarqueeSmoker:setText(self.m_pMarquee10, "10200274")
end

function EquipmentDMSelect_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentDMSelect_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentDMSelect_ui:onTakeOffClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick", pSender, event)
end

function EquipmentDMSelect_ui:onClickSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuitBtn", pSender, event)
end

function EquipmentDMSelect_ui:onClickGem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGem", pSender, event)
end

function EquipmentDMSelect_ui:onClickEquipStrength(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipStrength", pSender, event)
end

function EquipmentDMSelect_ui:onBoxBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxBtnClick", pSender, event)
end

function EquipmentDMSelect_ui:onShuijingBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShuijingBtnClick", pSender, event)
end

function EquipmentDMSelect_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function EquipmentDMSelect_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onAllButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllButtonClick", pSender, event)
end

function EquipmentDMSelect_ui:onClickFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter", pSender, event)
end

return EquipmentDMSelect_ui

