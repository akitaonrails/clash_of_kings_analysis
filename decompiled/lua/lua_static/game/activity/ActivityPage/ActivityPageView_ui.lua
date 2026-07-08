----------------------------
-- Author: Elex
-- Date: 2020-06-16 Tuesday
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
local ActivityPageView_ui = class("ActivityPageView_ui")

--#ui propertys


--#function
function ActivityPageView_ui:create(owner, viewType, paramTable)
	local ret = ActivityPageView_ui.new()
	CustomUtility:LoadUi("ActivityPageView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityPageView_ui:initLang()
end

function ActivityPageView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityPageView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityPageView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function ActivityPageView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.activity.ActivityPage.ActivityPageCell", 1, 4, "ActivityPageCell")
end

function ActivityPageView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityPageView_ui

