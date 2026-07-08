----------------------------
-- Author: Elex
-- Date: 2020-12-11 Friday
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
local QuickEquipmentMainView_v2020_ui = class("QuickEquipmentMainView_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentMainView_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentMainView_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentMainView_v2020.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentMainView_v2020_ui:initLang()
	LabelSmoker:setText(self.m_descLabel, "550074")
	LabelSmoker:setText(self.m_2desText, "660702")
end

function QuickEquipmentMainView_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentMainView_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentMainView_v2020_ui:onClickSwitchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSwitchBtn", pSender, event)
end

function QuickEquipmentMainView_v2020_ui:initTableView()
	TableViewSmoker:createView(self, "m_configList", "game.QuickEquipment_v2020.QuickEquipmentMainCell_v2020", 1, 6, "QuickEquipmentMainCell_v2020")
end

function QuickEquipmentMainView_v2020_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentMainView_v2020_ui

