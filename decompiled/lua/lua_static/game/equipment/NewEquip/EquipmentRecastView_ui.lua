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
local EquipmentRecastView_ui = class("EquipmentRecastView_ui")

--#ui propertys


--#function
function EquipmentRecastView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentRecastView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("EquipmentRecastView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentRecastView_ui:initLang()
	LabelSmoker:setText(self.m_probabilityLabel, "101553")
end

function EquipmentRecastView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentRecastView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentRecastView_ui:onAddGoodsBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddGoodsBtnClick", pSender, event)
end

function EquipmentRecastView_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function EquipmentRecastView_ui:onClickEquipCrtBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipCrtBtn", pSender, event)
end

function EquipmentRecastView_ui:onClickSaveCrtBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSaveCrtBtn", pSender, event)
end

function EquipmentRecastView_ui:onClickTipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipBtn", pSender, event)
end

function EquipmentRecastView_ui:onClickProbabilityBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickProbabilityBtn", pSender, event)
end

function EquipmentRecastView_ui:initTableView()
	TableViewSmoker:createView(self, "m_extraPropList", "game.equipment.NewEquip.EquipmentRecastCell", 1, 7, "EquipmentRecastCell")
	TableViewSmoker:createView(self, "m_desListTableView", "game.equipment.NewEquip.EquipmentRecastCell", 1, 12, "EquipmentRecastCell")
end

function EquipmentRecastView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentRecastView_ui

