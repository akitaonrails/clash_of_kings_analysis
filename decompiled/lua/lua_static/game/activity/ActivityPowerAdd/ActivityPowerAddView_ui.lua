----------------------------
-- Author: Elex
-- Date: 2026-03-12 Thursday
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
local ActivityPowerAddView_ui = class("ActivityPowerAddView_ui")

--#ui propertys


--#function
function ActivityPowerAddView_ui:create(owner, viewType, paramTable)
	local ret = ActivityPowerAddView_ui.new()
	CustomUtility:LoadUi("ActivityPowerAddView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityPowerAddView_ui:initLang()
	LabelSmoker:setText(self.m_lblTips1, "53152911")
end

function ActivityPowerAddView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityPowerAddView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityPowerAddView_ui:onBtnRuleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRuleClick", pSender, event)
end

function ActivityPowerAddView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.ActivityPowerAdd.ActivityPowerAddCell", 1, 1, "ActivityPowerAddCell")
end

function ActivityPowerAddView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityPowerAddView_ui

