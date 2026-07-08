----------------------------
-- Author: Elex
-- Date: 2020-12-02 Wednesday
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
local EquipmentGemBuffGroupCell_ui = class("EquipmentGemBuffGroupCell_ui")

--#ui propertys


--#function
function EquipmentGemBuffGroupCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBuffGroupCell_ui.new()
	CustomUtility:LoadUi("EquipmentGemBuffGroupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemBuffGroupCell_ui:initLang()
	LabelSmoker:setText(self.m_labelProcess, "133266")
end

function EquipmentGemBuffGroupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBuffGroupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemBuffGroupCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemBuffGroupGemCell", 0, 3, "EquipmentGemBuffGroupGemCell")
end

function EquipmentGemBuffGroupCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemBuffGroupCell_ui

