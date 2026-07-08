----------------------------
-- Author: Elex
-- Date: 2021-03-05 Friday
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
local QuickEquipmentDetailCrownView_v2020_ui = class("QuickEquipmentDetailCrownView_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailCrownView_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailCrownView_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailCrownView_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentDetailCrownView_v2020_ui:initLang()
end

function QuickEquipmentDetailCrownView_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailCrownView_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailCrownView_v2020_ui:onCrown1BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown1BtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2020_ui:onCrown2BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown2BtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2020_ui:onCrown3BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown3BtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2020_ui:onCrown4BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown4BtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2020_ui:onCrown5BtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrown5BtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2020_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.QuickEquipment_v2020.QuickEquipmentDetailCrownPropCell_v2020", 1, 5, "QuickEquipmentDetailCrownPropCell_v2020")
end

function QuickEquipmentDetailCrownView_v2020_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentDetailCrownView_v2020_ui

