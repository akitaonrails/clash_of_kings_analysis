----------------------------
-- Author: Elex
-- Date: 2023-08-28 Monday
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
local EquipmentRecastViewNew_ui = class("EquipmentRecastViewNew_ui")

--#ui propertys


--#function
function EquipmentRecastViewNew_ui:create(owner, viewType, paramTable)
	local ret = EquipmentRecastViewNew_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("EquipmentRecastViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentRecastViewNew_ui:initLang()
	LabelSmoker:setText(self.m_autoTitle, "52620500")
	LabelSmoker:setText(self.m_autoInstructions1, "350236")
	LabelSmoker:setText(self.m_autoInstructions2, "350236")
	LabelSmoker:setText(self.m_probabilityLabel, "101553")
	ButtonSmoker:setText(self.m_stopAutoBtn, "341")
	ButtonSmoker:setText(self.m_startAutoBtn, "123")
end

function EquipmentRecastViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentRecastViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentRecastViewNew_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentRecastViewNew_ui:onClickTipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipBtn", pSender, event)
end

function EquipmentRecastViewNew_ui:onAddGoodsBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddGoodsBtnClick", pSender, event)
end

function EquipmentRecastViewNew_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function EquipmentRecastViewNew_ui:onClickEquipCrtBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipCrtBtn", pSender, event)
end

function EquipmentRecastViewNew_ui:onClickSaveCrtBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSaveCrtBtn", pSender, event)
end

function EquipmentRecastViewNew_ui:onClickStopAutoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStopAutoBtn", pSender, event)
end

function EquipmentRecastViewNew_ui:onClickStartAuto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartAuto", pSender, event)
end

function EquipmentRecastViewNew_ui:onClickProbabilityBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickProbabilityBtn", pSender, event)
end

function EquipmentRecastViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_extraPropList", "game.equipment.NewEquip.EquipmentRecastCell", 1, 7, "EquipmentRecastCell")
	TableViewSmoker:createView(self, "m_desListTableView", "game.equipment.NewEquip.EquipmentRecastCell", 1, 12, "EquipmentRecastCell")
end

function EquipmentRecastViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentRecastViewNew_ui

