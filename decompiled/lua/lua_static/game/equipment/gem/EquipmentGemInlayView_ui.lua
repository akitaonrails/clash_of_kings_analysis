----------------------------
-- Author: Elex
-- Date: 2024-08-07 Wednesday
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
local EquipmentGemInlayView_ui = class("EquipmentGemInlayView_ui")

--#ui propertys


--#function
function EquipmentGemInlayView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemInlayView_ui.new()
	CustomUtility:LoadUi("EquipmentGemInlayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemInlayView_ui:initLang()
end

function EquipmentGemInlayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemInlayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemInlayView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemInlayCell", 1, 3, "EquipmentGemInlayCell")
end

function EquipmentGemInlayView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemInlayView_ui

