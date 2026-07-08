----------------------------
-- Author: Elex
-- Date: 2017-10-25 Wednesday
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
local NewEquipListView_ui = class("NewEquipListView_ui")

--#ui propertys


--#function
function NewEquipListView_ui:create(owner, viewType)
	local ret = NewEquipListView_ui.new()
	CustomUtility:LoadUi("NewEquipListView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewEquipListView_ui:initLang()
end

function NewEquipListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewEquipListView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function NewEquipListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.equipment.NewEquip.NewEquipListCell", 1, 7, "NewEquipListCell")
end

function NewEquipListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewEquipListView_ui

