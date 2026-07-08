----------------------------
-- Author: Elex
-- Date: 2021-03-17 Wednesday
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
local QuickEquipmentMainView_Green_ui = class("QuickEquipmentMainView_Green_ui")

--#ui propertys


--#function
function QuickEquipmentMainView_Green_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentMainView_Green_ui.new()
	CustomUtility:LoadUi("QuickEquipmentMainView_Green.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentMainView_Green_ui:initLang()
end

function QuickEquipmentMainView_Green_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentMainView_Green_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentMainView_Green_ui:initTableView()
	TableViewSmoker:createView(self, "m_configList", "game.QuickEquipment_v2020.QuickEquipmentMainCell_Green", 1, 4, "QuickEquipmentMainCell_Green")
end

function QuickEquipmentMainView_Green_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentMainView_Green_ui

