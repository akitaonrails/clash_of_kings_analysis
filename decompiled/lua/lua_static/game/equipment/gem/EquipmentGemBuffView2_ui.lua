----------------------------
-- Author: Elex
-- Date: 2020-11-24 Tuesday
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
local EquipmentGemBuffView2_ui = class("EquipmentGemBuffView2_ui")

--#ui propertys


--#function
function EquipmentGemBuffView2_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBuffView2_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("EquipmentGemBuffView2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemBuffView2_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF37, "52026129")
	LabelSmoker:setText(self.m_skillNameTxt, "52026128")
end

function EquipmentGemBuffView2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBuffView2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemBuffView2_ui:onControlButton34(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton34", pSender, event)
end

function EquipmentGemBuffView2_ui:onControlButton33(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton33", pSender, event)
end

function EquipmentGemBuffView2_ui:initTableView()
	TableViewSmoker:createView(self, "m_tabTableView", "game.equipment.gem.EquipmentGemBuffTabCell", 0, 5, "EquipmentGemBuffTabCell")
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemBuffGroupCell", 1, 3, "EquipmentGemBuffGroupCell")
	TableViewSmoker:createView(self, "m_tab2TableView", "game.equipment.gem.EquipmentGemBuffTab2Cell", 0, 4, "EquipmentGemBuffTab2Cell")
	TableViewSmoker:createView(self, "m_buffTableView", "game.magic.index.MagicIndexLabelCell", 1, 3, "MagicIndexLabelCell")
end

function EquipmentGemBuffView2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemBuffView2_ui

