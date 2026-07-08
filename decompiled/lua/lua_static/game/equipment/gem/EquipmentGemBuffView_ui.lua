----------------------------
-- Author: Elex
-- Date: 2020-01-13 Monday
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
local EquipmentGemBuffView_ui = class("EquipmentGemBuffView_ui")

--#ui propertys


--#function
function EquipmentGemBuffView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBuffView_ui.new()
	CustomUtility:LoadUi("EquipmentGemBuffView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentGemBuffView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "221292")
end

function EquipmentGemBuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemBuffView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function EquipmentGemBuffView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.equipment.gem.EquipmentGemCell", 1, 5, "EquipmentGemCell")
end

function EquipmentGemBuffView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentGemBuffView_ui

