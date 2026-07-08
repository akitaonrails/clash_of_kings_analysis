----------------------------
-- Author: Elex
-- Date: 2019-04-03 Wednesday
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
local QuickEquipmentDetailDragonView_ui = class("QuickEquipmentDetailDragonView_ui")

--#ui propertys


--#function
function QuickEquipmentDetailDragonView_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailDragonView_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailDragonView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentDetailDragonView_ui:initLang()
end

function QuickEquipmentDetailDragonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailDragonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailDragonView_ui:initTableView()
	TableViewSmoker:createView(self, "m_ListView", "game.QuickEquipment.QuickEquipmentDetailDragonCell", 1, 5, "DragonGarrisonCell")
end

function QuickEquipmentDetailDragonView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentDetailDragonView_ui

