----------------------------
-- Author: Elex
-- Date: 2024-08-22 Thursday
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
local EquipmentGemRateNewDialog_ui = class("EquipmentGemRateNewDialog_ui")

--#ui propertys


--#function
function EquipmentGemRateNewDialog_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRateNewDialog_ui.new()
	CustomUtility:LoadUi("EquipmentGemRateNewDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemRateNewDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "350405")
end

function EquipmentGemRateNewDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRateNewDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRateNewDialog_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function EquipmentGemRateNewDialog_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemRateNewCell", 1, 5, "EquipmentGemRateNewCell")
end

function EquipmentGemRateNewDialog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemRateNewDialog_ui

