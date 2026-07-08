----------------------------
-- Author: Elex
-- Date: 2017-08-21 21:00:29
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
local NewSuitListView_ui = class("NewSuitListView_ui")

--#ui propertys


--#function
function NewSuitListView_ui:create(owner, viewType)
	local ret = NewSuitListView_ui.new()
	CustomUtility:LoadUi("NewSuitListView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function NewSuitListView_ui:initLang()
end

function NewSuitListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewSuitListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewSuitListView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function NewSuitListView_ui:onClickSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuitBtn", pSender, event)
end

function NewSuitListView_ui:onClickStonBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStonBtn", pSender, event)
end

function NewSuitListView_ui:onClickRemouldSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRemouldSuitBtn", pSender, event)
end

function NewSuitListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.equipment.NewEquip.NewSuitListCell", 1, 6, "NewSuitListCell")
end

function NewSuitListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewSuitListView_ui

