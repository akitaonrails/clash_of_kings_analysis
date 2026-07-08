----------------------------
-- Author: Elex
-- Date: 2019-04-03 Wednesday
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
local QuickEquipmentDetailArrayView_ui = class("QuickEquipmentDetailArrayView_ui")

--#ui propertys


--#function
function QuickEquipmentDetailArrayView_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailArrayView_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailArrayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentDetailArrayView_ui:initLang()
	LabelSmoker:setText(self.m_propName, "9700204")
	LabelSmoker:setText(self.m_propValue, "119056")
end

function QuickEquipmentDetailArrayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailArrayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailArrayView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propTbl", "game.TacticalDeploy.TacticalDepBattlePropCell", 1, 9, "TacticalDepBattlePropCell")
	TableViewSmoker:createView(self, "m_selectTbl", "game.QuickEquipment.QuickEquipmentDetailArrayCell", 1, 3, "TacticalDepBattleSelectCell")
end

function QuickEquipmentDetailArrayView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentDetailArrayView_ui

