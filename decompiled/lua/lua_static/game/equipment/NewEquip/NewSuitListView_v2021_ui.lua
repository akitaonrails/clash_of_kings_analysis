----------------------------
-- Author: Elex
-- Date: 2021-08-10 Tuesday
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
local NewSuitListView_v2021_ui = class("NewSuitListView_v2021_ui")

--#ui propertys


--#function
function NewSuitListView_v2021_ui:create(owner, viewType, paramTable)
	local ret = NewSuitListView_v2021_ui.new()
	CustomUtility:LoadUi("NewSuitListView_v2021.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewSuitListView_v2021_ui:initLang()
end

function NewSuitListView_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewSuitListView_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewSuitListView_v2021_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function NewSuitListView_v2021_ui:onClickSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuitBtn", pSender, event)
end

function NewSuitListView_v2021_ui:onClickStonBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStonBtn", pSender, event)
end

function NewSuitListView_v2021_ui:onClickRemouldSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRemouldSuitBtn", pSender, event)
end

function NewSuitListView_v2021_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.equipment.NewEquip.NewSuitListCell_v2021", 1, 6, "NewSuitListCell_v2021")
end

function NewSuitListView_v2021_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewSuitListView_v2021_ui

