----------------------------
-- Author: Elex
-- Date: 2022-07-11 Monday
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
local ActivityAndCrossServerView_ui = class("ActivityAndCrossServerView_ui")

--#ui propertys


--#function
function ActivityAndCrossServerView_ui:create(owner, viewType, paramTable)
	local ret = ActivityAndCrossServerView_ui.new()
	CustomUtility:LoadUi("ActivityAndCrossServerView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityAndCrossServerView_ui:initLang()
	LabelSmoker:setText(self.m_lblTab1, "105383")
	LabelSmoker:setText(self.m_lblTab2, "132226")
end

function ActivityAndCrossServerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityAndCrossServerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityAndCrossServerView_ui:onTag1ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTag1ButtonClick", pSender, event)
end

function ActivityAndCrossServerView_ui:onTag2ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTag2ButtonClick", pSender, event)
end

function ActivityAndCrossServerView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activityCenter.ActivityListCell02", 1, 5, "ActivityListCell02")
end

function ActivityAndCrossServerView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityAndCrossServerView_ui

