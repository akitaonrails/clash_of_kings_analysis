----------------------------
-- Author: Elex
-- Date: 2021-03-22 Monday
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
local QuickSwitchEquipmentLayer_v2021_ui = class("QuickSwitchEquipmentLayer_v2021_ui")

--#ui propertys


--#function
function QuickSwitchEquipmentLayer_v2021_ui:create(owner, viewType, paramTable)
	local ret = QuickSwitchEquipmentLayer_v2021_ui.new()
	CustomUtility:LoadUi("QuickSwitchEquipmentLayer_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickSwitchEquipmentLayer_v2021_ui:initLang()
end

function QuickSwitchEquipmentLayer_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickSwitchEquipmentLayer_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickSwitchEquipmentLayer_v2021_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function QuickSwitchEquipmentLayer_v2021_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function QuickSwitchEquipmentLayer_v2021_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.QuickEquipment_v2020.QuickSwitchEquipmentCell_v2021", 0, 4, "QuickSwitchEquipmentCell_v2021")
end

function QuickSwitchEquipmentLayer_v2021_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickSwitchEquipmentLayer_v2021_ui

