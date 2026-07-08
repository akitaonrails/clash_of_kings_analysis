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
local EquipmentGemRateDialog_ui = class("EquipmentGemRateDialog_ui")

--#ui propertys


--#function
function EquipmentGemRateDialog_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRateDialog_ui.new()
	CustomUtility:LoadUi("EquipmentGemRateDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemRateDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "350405")
end

function EquipmentGemRateDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRateDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRateDialog_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function EquipmentGemRateDialog_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemRateCell", 1, 5, "EquipmentGemRateCell")
end

function EquipmentGemRateDialog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemRateDialog_ui

