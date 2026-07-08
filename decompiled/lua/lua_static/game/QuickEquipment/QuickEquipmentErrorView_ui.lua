----------------------------
-- Author: Elex
-- Date: 2018-06-15 Friday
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
local QuickEquipmentErrorView_ui = class("QuickEquipmentErrorView_ui")

--#ui propertys


--#function
function QuickEquipmentErrorView_ui:create(owner, viewType)
	local ret = QuickEquipmentErrorView_ui.new()
	CustomUtility:LoadUi("QuickEquipmentErrorView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentErrorView_ui:initLang()
end

function QuickEquipmentErrorView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentErrorView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentErrorView_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function QuickEquipmentErrorView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.QuickEquipment.QuickEquipmentErrorCell", 1, 4, "QuickEquipmentErrorCell")
end

function QuickEquipmentErrorView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentErrorView_ui

