----------------------------
-- Author: Elex
-- Date: 2023-07-05 Wednesday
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
local QuickEquipmentDetailDragonView_v2020_double_ui = class("QuickEquipmentDetailDragonView_v2020_double_ui")

--#ui propertys


--#function
function QuickEquipmentDetailDragonView_v2020_double_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailDragonView_v2020_double_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailDragonView_v2020_double.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentDetailDragonView_v2020_double_ui:initLang()
end

function QuickEquipmentDetailDragonView_v2020_double_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailDragonView_v2020_double_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailDragonView_v2020_double_ui:onCancelActiveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelActiveClick", pSender, event)
end

function QuickEquipmentDetailDragonView_v2020_double_ui:onCancelActiveBuildClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelActiveBuildClick", pSender, event)
end

function QuickEquipmentDetailDragonView_v2020_double_ui:initTableView()
	TableViewSmoker:createView(self, "m_ListView", "game.QuickEquipment_v2020.QuickEquipmentDetailDragonCell_v2020_double", 1, 7, "QuickEquipmentDetailDragonCell_v2020_double")
end

function QuickEquipmentDetailDragonView_v2020_double_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentDetailDragonView_v2020_double_ui

