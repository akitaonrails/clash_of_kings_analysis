----------------------------
-- Author: Elex
-- Date: 2020-07-09 Thursday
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
local EventCenterGloryView_ui = class("EventCenterGloryView_ui")

--#ui propertys


--#function
function EventCenterGloryView_ui:create(owner, viewType, paramTable)
	local ret = EventCenterGloryView_ui.new()
	CustomUtility:LoadUi("EventCenterGloryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EventCenterGloryView_ui:initLang()
end

function EventCenterGloryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EventCenterGloryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EventCenterGloryView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.EventCenter.EventCenterGloryCell", 1, 4, "EventCenterGloryCell")
end

function EventCenterGloryView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EventCenterGloryView_ui

