----------------------------
-- Author: Elex
-- Date: 2019-04-02 Tuesday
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
local QuickEquipmentMainView_v2_ui = class("QuickEquipmentMainView_v2_ui")

--#ui propertys


--#function
function QuickEquipmentMainView_v2_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentMainView_v2_ui.new()
	CustomUtility:LoadUi("QuickEquipmentMainView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentMainView_v2_ui:initLang()
end

function QuickEquipmentMainView_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentMainView_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentMainView_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_configList", "game.QuickEquipment.QuickEquipment_v2.QuickEquipmentMainCell_v2", 1, 6, "QuickEquipmentMainCell_v2")
end

function QuickEquipmentMainView_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentMainView_v2_ui

