----------------------------
-- Author: Elex
-- Date: 2026-06-11 Thursday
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
local GreenServerCardTaskView_ui = class("GreenServerCardTaskView_ui")

--#ui propertys


--#function
function GreenServerCardTaskView_ui:create(owner, viewType, paramTable)
	local ret = GreenServerCardTaskView_ui.new()
	CustomUtility:LoadUi("GreenServerCardTaskView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GreenServerCardTaskView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52792806")
end

function GreenServerCardTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenServerCardTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenServerCardTaskView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function GreenServerCardTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.GreenServerCard.GreenServerCardTaskCell", 1, 2, "GreenServerCardTaskCell")
end

function GreenServerCardTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GreenServerCardTaskView_ui

