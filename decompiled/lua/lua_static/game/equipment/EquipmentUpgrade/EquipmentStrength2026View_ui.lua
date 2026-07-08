----------------------------
-- Author: Elex
-- Date: 2026-04-21 Tuesday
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
local EquipmentStrength2026View_ui = class("EquipmentStrength2026View_ui")

--#ui propertys


--#function
function EquipmentStrength2026View_ui:create(owner, viewType, paramTable)
	local ret = EquipmentStrength2026View_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentStrength2026View.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentStrength2026View_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53109947")
	LabelSmoker:setText(self.m_nowAddLabel, "350117")
	LabelSmoker:setText(self.m_lbHint, "53142933")
	LabelSmoker:setText(self.m_pLabelTTF44, "53142938")
end

function EquipmentStrength2026View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentStrength2026View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentStrength2026View_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function EquipmentStrength2026View_ui:onClickLevelUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLevelUp", pSender, event)
end

function EquipmentStrength2026View_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

function EquipmentStrength2026View_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.EquipmentUpgrade.EquipmentStrength2026CostCell", 0, 3, "EquipmentStrength2026CostCell")
end

function EquipmentStrength2026View_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentStrength2026View_ui

