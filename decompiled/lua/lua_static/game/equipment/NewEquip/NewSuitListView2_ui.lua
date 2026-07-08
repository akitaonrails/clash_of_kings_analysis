----------------------------
-- Author: Elex
-- Date: 2022-05-25 Wednesday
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
local NewSuitListView2_ui = class("NewSuitListView2_ui")

--#ui propertys


--#function
function NewSuitListView2_ui:create(owner, viewType, paramTable)
	local ret = NewSuitListView2_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("NewSuitListView2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewSuitListView2_ui:initLang()
end

function NewSuitListView2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewSuitListView2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewSuitListView2_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function NewSuitListView2_ui:initTableView()
	TableViewSmoker:createView(self, "m_prosTableView", "game.equipment.NewEquip.NewEquipListProCell", 1, 3, "NewEquipListProCell")
	TableViewSmoker:createView(self, "m_colorTableView", "game.equipment.NewEquip.NewEquipListColorCell", 0, 6, "NewEquipListColorCell")
	TableViewSmoker:createView(self, "m_listTableView", "game.equipment.NewEquip.NewEquipListCell", 1, 10, "NewEquipListCell")
end

function NewSuitListView2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewSuitListView2_ui

