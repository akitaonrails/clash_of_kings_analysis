----------------------------
-- Author: Elex
-- Date: 2020-05-08 Friday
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
local NewEquipListCell_ui = class("NewEquipListCell_ui")

--#ui propertys


--#function
function NewEquipListCell_ui:create(owner, viewType, paramTable)
	local ret = NewEquipListCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("NewEquipListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewEquipListCell_ui:initLang()
end

function NewEquipListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewEquipListCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.equipment.NewEquip.NewEquipLabelCell", 1, 10, "NewEquipLabelCell")
	TableViewSmoker:createView(self, "m_colorTableView", "game.equipment.NewEquip.NewEquipListColorNumCell", 0, 5, "NewEquipListColorNumCell")
end

function NewEquipListCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewEquipListCell_ui

