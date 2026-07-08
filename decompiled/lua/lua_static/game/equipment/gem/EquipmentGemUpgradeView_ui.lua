----------------------------
-- Author: Elex
-- Date: 2023-08-11 Friday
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
local EquipmentGemUpgradeView_ui = class("EquipmentGemUpgradeView_ui")

--#ui propertys


--#function
function EquipmentGemUpgradeView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemUpgradeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentGemUpgradeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemUpgradeView_ui:initLang()
	ButtonSmoker:setText(self.m_btnAutoAdd, "221271")
	ButtonSmoker:setText(self.m_btnUpgrade, "221272")
end

function EquipmentGemUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemUpgradeView_ui:onClickBtnAutoAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAutoAdd", pSender, event)
end

function EquipmentGemUpgradeView_ui:onClickBtnUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUpgrade", pSender, event)
end

function EquipmentGemUpgradeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemCell", 1, 1, "EquipmentGemCell")
end

function EquipmentGemUpgradeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemUpgradeView_ui

