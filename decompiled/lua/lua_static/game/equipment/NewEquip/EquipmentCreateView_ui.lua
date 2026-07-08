----------------------------
-- Author: Elex
-- Date: 2020-05-09 Saturday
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
local EquipmentCreateView_ui = class("EquipmentCreateView_ui")

--#ui propertys


--#function
function EquipmentCreateView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentCreateView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(306, true)
	CustomUtility:LoadUi("NewEquipMentCreateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentCreateView_ui:initLang()
end

function EquipmentCreateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentCreateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentCreateView_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function EquipmentCreateView_ui:onClickEquipCrtBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipCrtBtn", pSender, event)
end

function EquipmentCreateView_ui:onClickSpeedBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpeedBtn", pSender, event)
end

function EquipmentCreateView_ui:onClickTipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipBtn", pSender, event)
end

function EquipmentCreateView_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function EquipmentCreateView_ui:onClickGoToBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoToBtn", pSender, event)
end

function EquipmentCreateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_desListTableView", "game.equipment.NewEquip.NewEquipMentCreateCell", 1, 10, "NewEquipMentCreateCell")
end

function EquipmentCreateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentCreateView_ui

