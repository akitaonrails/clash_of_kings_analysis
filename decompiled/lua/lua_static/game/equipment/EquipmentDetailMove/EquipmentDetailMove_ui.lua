----------------------------
-- Author: Elex
-- Date: 2021-04-12 Monday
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
local EquipmentDetailMove_ui = class("EquipmentDetailMove_ui")

--#ui propertys


--#function
function EquipmentDetailMove_ui:create(owner, viewType, paramTable)
	local ret = EquipmentDetailMove_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("NewEquipmentDetailMove.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentDetailMove_ui:initLang()
	LabelSmoker:setText(self.m_lblUseDesc, "671743")
	LabelSmoker:setText(self.m_lblUseDesc1, "671744")
	LabelSmoker:setText(self.m_lblUseDesc2, "671745")
	ButtonSmoker:setText(self.m_btnMove, "10200269")
end

function EquipmentDetailMove_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentDetailMove_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentDetailMove_ui:onBoxBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxBtnClick", pSender, event)
end

function EquipmentDetailMove_ui:onShuijingBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShuijingBtnClick", pSender, event)
end

function EquipmentDetailMove_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function EquipmentDetailMove_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function EquipmentDetailMove_ui:onClickGet1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet1", pSender, event)
end

function EquipmentDetailMove_ui:onClickSelect1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect1", pSender, event)
end

function EquipmentDetailMove_ui:onClickGet2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet2", pSender, event)
end

function EquipmentDetailMove_ui:onClickSelect2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect2", pSender, event)
end

function EquipmentDetailMove_ui:onClickEquip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip", pSender, event)
end

function EquipmentDetailMove_ui:onClickEquip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquip", pSender, event)
end

function EquipmentDetailMove_ui:onClickPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPreview", pSender, event)
end

function EquipmentDetailMove_ui:onClickMove(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMove", pSender, event)
end

return EquipmentDetailMove_ui

