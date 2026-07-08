----------------------------
-- Author: Elex
-- Date: 2024-08-28 Wednesday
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
local EquipmentGemRefineSelectDialog_ui = class("EquipmentGemRefineSelectDialog_ui")

--#ui propertys


--#function
function EquipmentGemRefineSelectDialog_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineSelectDialog_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentGemRefineSelectDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemRefineSelectDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52132235")
	ButtonSmoker:setText(self.m_btn, "110031")
end

function EquipmentGemRefineSelectDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineSelectDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRefineSelectDialog_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function EquipmentGemRefineSelectDialog_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function EquipmentGemRefineSelectDialog_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemRefineGroupCell", 1, 3, "EquipmentGemRefineGroupCell")
end

function EquipmentGemRefineSelectDialog_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemRefineSelectDialog_ui

