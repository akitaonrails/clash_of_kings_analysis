----------------------------
-- Author: Elex
-- Date: 2020-12-01 Tuesday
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
local QuickEquipmentDetailMagicView_v2020_ui = class("QuickEquipmentDetailMagicView_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailMagicView_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailMagicView_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailMagicView_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentDetailMagicView_v2020_ui:initLang()
end

function QuickEquipmentDetailMagicView_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailMagicView_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailMagicView_v2020_ui:onInfoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoButtonClick", pSender, event)
end

function QuickEquipmentDetailMagicView_v2020_ui:initTableView()
	TableViewSmoker:createView(self, "tbl_tab", "game.QuickEquipment_v2020.QuickEquipmentDetailMagicTitleCell_v2020", 0, 5, "QuickEquipmentDetailMagicTitleCell_v2020")
	TableViewSmoker:createView(self, "tbl_icon", "game.QuickEquipment_v2020.QuickEquipmentDetailMagicIconCell_v2020", 0, 4, "QuickEquipmentDetailMagicIconCell_v2020")
	TableViewSmoker:createView(self, "tbl_skill", "game.QuickEquipment_v2020.QuickEquipmentDetailMagicCell_v2020", 1, 4, "QuickEquipmentDetailMagicCell_v2020")
end

function QuickEquipmentDetailMagicView_v2020_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentDetailMagicView_v2020_ui

