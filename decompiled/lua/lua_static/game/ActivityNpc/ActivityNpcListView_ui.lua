----------------------------
-- Author: Elex
-- Date: 2020-03-05 Thursday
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
local ActivityNpcListView_ui = class("ActivityNpcListView_ui")

--#ui propertys


--#function
function ActivityNpcListView_ui:create(owner, viewType, paramTable)
	local ret = ActivityNpcListView_ui.new()
	CustomUtility:LoadUi("ActivityNpcListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityNpcListView_ui:initLang()
end

function ActivityNpcListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityNpcListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityNpcListView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ActivityNpcListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.ActivityNpc.ActivityNpcListCell", 1, 6, "ActivityNpcListCell")
end

function ActivityNpcListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityNpcListView_ui

