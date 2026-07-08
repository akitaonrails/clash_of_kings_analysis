----------------------------
-- Author: Elex
-- Date: 2020-11-26 Thursday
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
local QuickEquipmentChangeView_v2020_ui = class("QuickEquipmentChangeView_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentChangeView_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentChangeView_v2020_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuickEquipmentChangeView_v2020.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentChangeView_v2020_ui:initLang()
end

function QuickEquipmentChangeView_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentChangeView_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentChangeView_v2020_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function QuickEquipmentChangeView_v2020_ui:onClickStore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStore", pSender, event)
end

function QuickEquipmentChangeView_v2020_ui:onClickBackBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBackBtn", pSender, event)
end

function QuickEquipmentChangeView_v2020_ui:initTableView()
	TableViewSmoker:createView(self, "m_titleTableView", "game.QuickEquipment_v2020.QuickEquipmentChangeTabCell_v2020", 0, 6, "QuickEquipmentChangeTabCell_v2020")
end

function QuickEquipmentChangeView_v2020_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentChangeView_v2020_ui

