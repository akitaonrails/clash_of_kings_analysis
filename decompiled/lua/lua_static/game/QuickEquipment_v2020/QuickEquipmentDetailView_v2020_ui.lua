----------------------------
-- Author: Elex
-- Date: 2020-11-23 Monday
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
local QuickEquipmentDetailView_v2020_ui = class("QuickEquipmentDetailView_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailView_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailView_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailView_v2020.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentDetailView_v2020_ui:initLang()
end

function QuickEquipmentDetailView_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailView_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailView_v2020_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_tab", "game.QuickEquipment_v2020.QuickEquipmentDetailTabCell_v2020", 0, 6, "QuickEquipmentDetailTabCell_v2020")
	TableViewSmoker:createView(self, "m_tableView", "game.QuickEquipment_v2020.QuickEquipmentDetailCell_v2020", 1, 8, "QuickEquipmentDetailCell_v2020")
end

function QuickEquipmentDetailView_v2020_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentDetailView_v2020_ui

