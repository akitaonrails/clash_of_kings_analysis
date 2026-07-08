----------------------------
-- Author: Elex
-- Date: 2019-05-05 Sunday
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
local RamadanMakePilafChooseView_ui = class("RamadanMakePilafChooseView_ui")

--#ui propertys


--#function
function RamadanMakePilafChooseView_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafChooseView_ui.new()
	CustomUtility:LoadUi("RamadanMakePilafChooseView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RamadanMakePilafChooseView_ui:initLang()
	LabelSmoker:setText(self.m_labelNoCakeTip, "650053")
end

function RamadanMakePilafChooseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafChooseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMakePilafChooseView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function RamadanMakePilafChooseView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableListView", "game.activity.RamadanActivity.RamadanMakePilafChooseCell", 1, 2, "RamadanMakePilafChooseCell")
end

function RamadanMakePilafChooseView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RamadanMakePilafChooseView_ui

