----------------------------
-- Author: Elex
-- Date: 2019-08-05 Monday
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
local Glory6StrengthenBlessInfoView_ui = class("Glory6StrengthenBlessInfoView_ui")

--#ui propertys


--#function
function Glory6StrengthenBlessInfoView_ui:create(owner, viewType, paramTable)
	local ret = Glory6StrengthenBlessInfoView_ui.new()
	CustomUtility:LoadUi("Glory6StrengthenBlessInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function Glory6StrengthenBlessInfoView_ui:initLang()
	LabelSmoker:setText(self.m_nameLabel, "132146")
end

function Glory6StrengthenBlessInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6StrengthenBlessInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6StrengthenBlessInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Glory6.Glory6StrengthenBlessInfoCell", 1, 11, "Glory6StrengthenBlessInfoCell")
end

function Glory6StrengthenBlessInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return Glory6StrengthenBlessInfoView_ui

