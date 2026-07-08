----------------------------
-- Author: Elex
-- Date: 2024-12-10 Tuesday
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
local ActivityBlessingTab1Cell_ui = class("ActivityBlessingTab1Cell_ui")

--#ui propertys


--#function
function ActivityBlessingTab1Cell_ui:create(owner, viewType, paramTable)
	local ret = ActivityBlessingTab1Cell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ActivityBlessingTab1Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityBlessingTab1Cell_ui:initLang()
end

function ActivityBlessingTab1Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityBlessingTab1Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityBlessingTab1Cell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.civilization.BlessingNew.ActivityBlessingRewardCell", 0, 10, "ActivityBlessingRewardCell")
end

function ActivityBlessingTab1Cell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityBlessingTab1Cell_ui

